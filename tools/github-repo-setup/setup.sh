#!/usr/bin/env bash
# Apply the repository settings this template expects, using the GitHub CLI.
#
# Usage: bash tools/github-repo-setup/setup.sh [--dry-run] [owner/repo]
#
# Needs `gh` (https://cli.github.com), signed in with `gh auth login` as a user who
# administers the repository. Run it from a clone, or pass owner/repo.
#
# What it does:
#   - squash merge only, with the pull request title and description as the commit message
#     (the version markers in them are what the release workflow reads)
#   - delete branches after merge, turn off wiki and projects
#   - read-only default workflow token, and no approving pull requests from workflows
#   - create the "release" environment, limited to the main branch, which holds the secrets
#     (if the plan does not allow it, the secrets become repository secrets)
#   - set the BUTLER_API_KEY secret, and the Android signing secrets if you want them,
#     as secrets of that environment (pull requests cannot read them)
#   - set the AUTO_PUBLISH variable (publish on every merge to main, or only on request)
#   - optionally write .github/CODEOWNERS (not committed)
#
# Not done here (needs the website or a paid plan for private repositories):
# branch protection or rulesets, required reviewers on the environment, and the
# fork pull request approval setting. See docs/guides/settings.md.
set -euo pipefail

DRY_RUN=false
REPO=""

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        -h|--help) sed -n '2,25p' "$0"; exit 0 ;;
        */*) REPO="$arg" ;;
        *) echo "Unknown argument: $arg"; exit 1 ;;
    esac
done

if ! command -v gh >/dev/null 2>&1; then
    echo "Error: the GitHub CLI (gh) is not installed. See https://cli.github.com"
    exit 1
fi

if [[ "$DRY_RUN" != true ]] && ! gh auth status >/dev/null 2>&1; then
    echo "Error: not signed in. Run: gh auth login"
    exit 1
fi

if [[ -z "$REPO" ]]; then
    REPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null || true)
fi
if [[ -z "$REPO" ]]; then
    echo "Error: could not tell which repository to use. Pass owner/repo."
    exit 1
fi

run() {
    echo "+ $*"
    if [[ "$DRY_RUN" != true ]]; then
        "$@"
    fi
}

ask() {
    local prompt="$1" default="$2" answer
    read -rp "$prompt " answer
    echo "${answer:-$default}"
}

echo "Repository: $REPO"
[[ "$DRY_RUN" == true ]] && echo "(dry run - nothing will be changed)"
echo

echo "This script will change settings on GitHub for the repository above:"
echo "  - merge settings (squash only, delete branches after merging), no wiki or projects, and auto-merge if you say yes"
echo "  - Actions: the workflow gets read-only access by default"
echo "  - a release environment limited to the main branch, and the AUTO_PUBLISH variable"
echo "  - optionally secrets for itch.io, Android, Steam, GOG and release announcements, GitHub Pages, and a CODEOWNERS file"
echo "It does not change files in your project except the optional CODEOWNERS file."
echo
read -rp "Continue? [y/N] " confirm
[[ "$confirm" == "y" ]] || { echo "Cancelled."; exit 0; }
echo

description=$(ask "Repository description (empty to keep the current one):" "")
template=$(ask "Make this a template repository? [y/N]" "n")
echo "Auto-merge lets a pull request merge by itself once its checks pass. A merge queue needs it, and so does"
echo "gh pr merge when a queue is on. It changes nothing until someone asks for it on a pull request."
auto_merge=$(ask "Allow auto-merge? [y/N]" "n")

edit_args=(
    --enable-squash-merge
    --enable-merge-commit=false
    --enable-rebase-merge=false
    --delete-branch-on-merge
    --enable-wiki=false
    --enable-projects=false
)
[[ -n "$description" ]] && edit_args+=(--description "$description")
[[ "$template" =~ ^[yY] ]] && edit_args+=(--template)
[[ "$auto_merge" =~ ^[yY] ]] && edit_args+=(--enable-auto-merge)

echo
echo "Repository settings"
run gh repo edit "$REPO" "${edit_args[@]}"
run gh api --silent -X PATCH "repos/$REPO" \
    -f squash_merge_commit_title=PR_TITLE \
    -f squash_merge_commit_message=PR_BODY

echo
echo "Actions permissions"
run gh api --silent -X PUT "repos/$REPO/actions/permissions/workflow" \
    -f default_workflow_permissions=read \
    -F can_approve_pull_request_reviews=false

echo
echo "Environment: release (main branch only)"
echo "+ gh api -X PUT repos/$REPO/environments/release  (custom branch policies)"
use_env=true
if [[ "$DRY_RUN" != true ]]; then
    if ! printf '{"deployment_branch_policy":{"protected_branches":false,"custom_branch_policies":true}}' \
        | gh api --silent -X PUT "repos/$REPO/environments/release" --input -; then
        use_env=false
        echo "Warning: the release environment could not be created. Some plans do not allow environments in"
        echo "private repositories. The secrets below will be stored as repository secrets instead."
        echo "Remove the environment: release lines from .github/workflows/ci.yml."
        echo "See docs/guides/settings.md#plans-and-private-repositories"
    fi
fi
if [[ "$use_env" == true ]]; then
    run gh api --silent -X POST "repos/$REPO/environments/release/deployment-branch-policies" -f name=main
fi

echo
echo "Publishing"
echo "  yes = every merge to main is released (tag, GitHub release, itch.io)"
echo "  no  = merges only build, and you release from the Actions tab with Run workflow"
auto_publish=$(ask "Publish automatically on every merge to main? [Y/n]" "y")
if [[ "$auto_publish" =~ ^[nN] ]]; then
    run gh variable set AUTO_PUBLISH --repo "$REPO" --body false
else
    run gh variable set AUTO_PUBLISH --repo "$REPO" --body true
fi

echo
if [[ "$use_env" == true ]]; then
    echo "Secrets (stored in the release environment)"
else
    echo "Secrets (stored as repository secrets)"
fi
set_secret() {
    local name="$1" value="$2"
    local scope=(--env release)
    [[ "$use_env" == true ]] || scope=()
    echo "+ gh secret set $name ${scope[*]} --repo $REPO"
    if [[ "$DRY_RUN" != true ]]; then
        printf '%s' "$value" | gh secret set "$name" "${scope[@]}" --repo "$REPO"
    fi
}

read -rsp "itch.io API key for BUTLER_API_KEY (empty to skip): " butler_key
echo
[[ -n "$butler_key" ]] && set_secret BUTLER_API_KEY "$butler_key"

android=$(ask "Set the Android signing secrets now? [y/N]" "n")
if [[ "$android" =~ ^[yY] ]]; then
    read -rp "Path to the .base64 file made by tools/android-keystore/create.sh: " b64_file
    if [[ ! -f "$b64_file" ]]; then
        echo "File not found, skipping Android secrets."
    else
        read -rp "Key alias: " alias_name
        read -rsp "Keystore password: " store_password
        echo
        set_secret ANDROID_KEYSTORE_BASE64 "$(cat "$b64_file")"
        set_secret ANDROID_KEYSTORE_ALIAS "$alias_name"
        set_secret ANDROID_KEYSTORE_PASSWORD "$store_password"
        echo "Remember to set BUILD_ANDROID to \"true\" in .github/workflows/ci.yml."
    fi
fi

steam=$(ask "Set the Steam secrets now? [y/N]" "n")
if [[ "$steam" =~ ^[yY] ]]; then
    read -rp "Steam build account name: " steam_user
    read -rsp "Steam build account password: " steam_password
    echo
    read -rp "Path to the .base64 file made as described in docs/extras/steam.md: " steam_file
    if [[ -z "$steam_user" || -z "$steam_password" || ! -f "$steam_file" ]]; then
        echo "Something is missing or the file was not found, skipping Steam secrets."
    else
        set_secret STEAM_USERNAME "$steam_user"
        set_secret STEAM_PASSWORD "$steam_password"
        set_secret STEAM_CONFIG_VDF "$(cat "$steam_file")"
        echo "Remember to fill in the Steam values and set DEPLOY_STEAM to \"true\" in .github/workflows/ci.yml."
    fi
fi

gog=$(ask "Set the GOG secrets now? [y/N]" "n")
if [[ "$gog" =~ ^[yY] ]]; then
    read -rp "GOG upload account name: " gog_user
    read -rsp "GOG upload account password: " gog_password
    echo
    read -rsp "GOG client secret: " gog_client_secret
    echo
    read -rsp "Private address of the Pipeline Builder: " gog_url
    echo
    read -rp "SHA-256 checksum of the Pipeline Builder (empty to skip the check): " gog_sha
    if [[ -z "$gog_user" || -z "$gog_password" || -z "$gog_client_secret" || -z "$gog_url" ]]; then
        echo "Something is missing, skipping GOG secrets."
    else
        set_secret GOG_USERNAME "$gog_user"
        set_secret GOG_PASSWORD "$gog_password"
        set_secret GOG_CLIENT_SECRET "$gog_client_secret"
        set_secret GOG_PIPELINE_BUILDER_URL "$gog_url"
        [[ -n "$gog_sha" ]] && set_secret GOG_PIPELINE_BUILDER_SHA256 "$gog_sha"
        echo "Remember to fill in the files in gog/ and set DEPLOY_GOG to \"true\" in .github/workflows/ci.yml."
    fi
fi

read -rsp "Webhook address for release announcements, ANNOUNCE_WEBHOOK_URL (empty to skip): " announce_url
echo
if [[ -n "$announce_url" ]]; then
    set_secret ANNOUNCE_WEBHOOK_URL "$announce_url"
    echo "Remember to set ANNOUNCE to \"discord\" or \"slack\" in .github/workflows/ci.yml."
fi

echo
echo "GitHub Pages"
echo "  Needed only for DEPLOY_PAGES. It publishes the web build on a github.io address."
echo "  It is free for public repositories. Private repositories need a paid plan."
pages=$(ask "Turn on GitHub Pages with GitHub Actions as the source? [y/N]" "n")
if [[ "$pages" =~ ^[yY] ]]; then
    if [[ "$DRY_RUN" == true ]]; then
        echo "+ gh api -X POST repos/$REPO/pages -f build_type=workflow"
    elif gh api --silent -X POST "repos/$REPO/pages" -f build_type=workflow 2>/dev/null \
        || gh api --silent -X PUT "repos/$REPO/pages" -f build_type=workflow 2>/dev/null; then
        echo "GitHub Pages is on. Remember to set DEPLOY_PAGES to \"true\" in .github/workflows/ci.yml."
    else
        echo "Could not turn on GitHub Pages. Your plan may not allow it for this repository."
        echo "You can try in Settings > Pages."
    fi
fi

echo
echo "Code owners"
echo "  Changes to the workflow, export presets and tools can then need your review."
echo "  It only has an effect once the main branch rule requires review from code owners."
owners=$(ask "Write .github/CODEOWNERS for you? [y/N]" "n")
if [[ "$owners" =~ ^[yY] ]]; then
    root=$(git rev-parse --show-toplevel 2>/dev/null || true)
    if [[ -z "$root" ]]; then
        echo "Not inside a clone, skipping."
    elif [[ -e "$root/.github/CODEOWNERS" ]]; then
        echo "$root/.github/CODEOWNERS already exists, leaving it alone."
    else
        if [[ "$DRY_RUN" == true ]]; then
            login="your-github-username"
        else
            login=$(gh api user --jq .login)
        fi
        echo "+ write $root/.github/CODEOWNERS for @$login"
        if [[ "$DRY_RUN" != true ]]; then
            mkdir -p "$root/.github"
            {
                echo "# Who has to review changes to these files. Add your teammates, or a team."
                echo "# Needs \"Require review from Code Owners\" in the main branch rule."
                echo "/.github/ @$login"
                echo "/project/export_presets.cfg @$login"
                echo "/tools/ @$login"
            } > "$root/.github/CODEOWNERS"
            echo "Written. Review it and commit it."
        fi
    fi
fi

echo
echo "Done. These are the settings that are still manual, see docs/guides/settings.md:"
echo "  - a rule that protects the main branch (needs a paid plan on a private repository)"
echo "  - Actions > General: which workflows may run, and the approval rule for pull requests from forks"
echo "  - for a team: who can approve releases (environment reviewers need GitHub Enterprise on a private repository)"
echo "Open the Actions tab to see the first run."
