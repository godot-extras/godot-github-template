#!/usr/bin/env bash
# Rename a new project created from this template: workflow settings, export presets,
# bundle identifier, game title and README.
#
# Usage: bash tools/local-project-setup/run.sh [--dry-run]
#
# Run it once, on a fresh copy of the template. Do not run it on an existing game, it
# overwrites the README and the names in the export presets.
# Needs bash, sed and awk (Linux, macOS, WSL or Git Bash).
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../.."

DRY_RUN=false
WORKFLOW=".github/workflows/ci.yml"
PRESETS="project/export_presets.cfg"
GODOT_PROJECT="project/project.godot"
BUNDLE_PREFIX="com.example"

case "${1:-}" in
    "") ;;
    --dry-run) DRY_RUN=true ;;
    *) echo "Usage: bash tools/local-project-setup/run.sh [--dry-run]"; exit 1 ;;
esac

# Escape text for the replacement part of an s### command.
sed_escape() {
    printf '%s' "$1" | sed 's/[\\&#]/\\&/g'
}

# Escape text that goes inside a double-quoted Godot or cfg string.
godot_escape() {
    printf '%s' "$1" | sed 's/[\\"]/\\&/g'
}

# Usage: change_file <file> <description> <sed expression>
change_file() {
    local file="$1" description="$2" expression="$3"

    echo "Changing: $file"
    echo "  $description"

    if [[ "$DRY_RUN" == true ]]; then
        echo "  (dry run - no changes made)"
    else
        sed -E -i.bak "$expression" "$file"
        rm -f "$file.bak"
    fi
}

# Make sure "key=value" exists in [section]. Adds it, or updates it if it differs.
ensure_setting() {
    local file="$1" section="$2" key="$3" value="$4"
    local current

    echo "Checking: [$section] $key"

    current=$(awk -v s="$section" -v k="$key" '
        $0 == "[" s "]" { in_section = 1; next }
        /^\[/ { in_section = 0 }
        in_section && index($0, k "=") == 1 { print; exit }
    ' "$file")

    if [[ "$current" == "$key=$value" ]]; then
        echo "  Already set."
        return
    fi

    if [[ -n "$current" ]]; then
        echo "  Updating $current -> $key=$value"
    else
        echo "  Adding $key=$value"
    fi

    if [[ "$DRY_RUN" == true ]]; then
        return
    fi

    local tmp
    tmp=$(mktemp)
    EXISTS="$current" VALUE="$value" awk -v s="$section" -v k="$key" '
        $0 == "[" s "]" {
            print; in_section = 1; seen = 1
            if (ENVIRON["EXISTS"] == "") { print k "=" ENVIRON["VALUE"]; done = 1 }
            next
        }
        /^\[/ { in_section = 0 }
        in_section && !done && index($0, k "=") == 1 { print k "=" ENVIRON["VALUE"]; done = 1; next }
        { print }
        END { if (!seen) { print ""; print "[" s "]"; print k "=" ENVIRON["VALUE"] } }
    ' "$file" > "$tmp"
    cat "$tmp" > "$file"
    rm -f "$tmp"
}

update_readme() {
    local file="README.md" slug

    echo "Changing: $file"
    echo "  Setting title to: # $display_name"

    if [[ "$DRY_RUN" == true ]]; then
        echo "  (dry run - no changes made)"
        return
    fi

    # Add a status badge when origin is a GitHub repository.
    slug=$(git remote get-url origin 2>/dev/null | sed -E 's#^(git@github\.com:|https://github\.com/)##; s#\.git$##' || true)

    {
        printf '# %s\n' "$display_name"
        if [[ "$slug" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
            printf '\n[![CI](https://github.com/%s/actions/workflows/ci.yml/badge.svg)](https://github.com/%s/actions/workflows/ci.yml)\n' "$slug" "$slug"
        fi
        printf '\nSetup and release notes: [docs/README.md](docs/README.md)\n'
    } > "$file"
}

for required in "$PRESETS" "$GODOT_PROJECT" "$WORKFLOW"; do
    if [[ ! -f "$required" ]]; then
        echo "Error: this does not look like the template. Missing $required."
        exit 1
    fi
done

echo "Answer four questions. Examples are in brackets."
echo
echo "Project name: lowercase words joined with - . It names your export files, and it must be the"
echo "last part of your itch.io page address (itch.io/.../my-first-game)."
read -rp "Project name (my-first-game): " project_name
echo "Display name: the title players see."
read -rp "Display name (My First Game): " display_name
echo "Bundle identifier prefix: a reverse domain name you own. Keep the default if unsure."
read -rp "Bundle identifier prefix [$BUNDLE_PREFIX]: " input_prefix
bundle_prefix="${input_prefix:-$BUNDLE_PREFIX}"
echo "itch.io username: the first part of your itch.io page address. Press Enter to skip itch.io."
read -rp "itch.io username (or Enter to skip): " itchio_username

if [[ ! "$project_name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    echo "Project name must be lowercase letters and numbers joined with - (e.g. my-awesome-game)."
    exit 1
fi

if [[ -z "${display_name// }" ]]; then
    echo "Display name cannot be empty."
    exit 1
fi

if [[ ! "$bundle_prefix" =~ ^[a-zA-Z][a-zA-Z0-9]*(\.[a-zA-Z][a-zA-Z0-9]*)+$ ]]; then
    echo "Bundle identifier prefix must look like a reverse domain (e.g. com.example). Use letters and numbers only, each part starting with a letter, because Android does not allow a hyphen."
    exit 1
fi

if [[ -n "$itchio_username" && ! "$itchio_username" =~ ^[a-zA-Z0-9_-]+$ ]]; then
    echo "itch.io username may only contain letters, numbers, underscores, and hyphens."
    exit 1
fi

# The last part of the prefix, with a capital letter, is the company name.
company_name="${bundle_prefix##*.}"
company_name="$(printf '%s' "${company_name:0:1}" | tr '[:lower:]' '[:upper:]')${company_name:1}"

# Values are escaped for the file they go into, then for sed.
name_e=$(sed_escape "$project_name")
prefix_e=$(sed_escape "$bundle_prefix")
itch_e=$(sed_escape "$itchio_username")
display_e=$(sed_escape "$(godot_escape "$display_name")")
company_e=$(sed_escape "$(godot_escape "$company_name")")

echo
echo "Initializing project:"
echo "  Internal name: $project_name"
echo "  Display name:  $display_name"
echo "  Bundle ID:     $bundle_prefix.$project_name"
if [[ -n "$itchio_username" ]]; then
    echo "  itch.io:       $itchio_username/$project_name"
else
    echo "  itch.io:       skipped (releases only go to GitHub)"
fi
echo

if [[ "$DRY_RUN" != true ]]; then
    read -rp "Continue? [y/N] " confirm

    if [[ "$confirm" != "y" ]]; then
        echo "Cancelled."
        exit 0
    fi
fi

echo

change_file "$WORKFLOW" "Setting PROJECT_NAME to $project_name" \
    's#^( *PROJECT_NAME: ).*$#\1"'"$name_e"'"#'

change_file "$WORKFLOW" "Disabling Android builds by default" \
    's#^( *BUILD_ANDROID: ).*$#\1"false"#'

if [[ -n "$itchio_username" ]]; then
    change_file "$WORKFLOW" "Setting ITCHIO_USERNAME to $itchio_username" \
        's#^( *ITCHIO_USERNAME: ).*$#\1"'"$itch_e"'"#'
    change_file "$WORKFLOW" "Turning on the itch.io upload (DEPLOY_ITCH)" \
        's#^( *DEPLOY_ITCH: ).*$#\1"true"#'
fi

change_file "$PRESETS" "Updating export filenames" \
    's#^(export_path=".*/)[^/"]+\.(exe|zip|apk)"#\1'"$name_e"'.\2"#'

change_file "$PRESETS" "Updating bundle identifier" \
    's#^(application/bundle_identifier=")[^"]*(")#\1'"$prefix_e.$name_e"'\2#'

# shellcheck disable=SC2016 # \$genname is literal text in the preset, not a shell variable
change_file "$PRESETS" "Updating package unique name" \
    's#^(package/unique_name=")[^"]*(\$genname")#\1'"$prefix_e"'.\2#'

change_file "$PRESETS" "Updating Windows product name" \
    's#^(application/product_name=")[^"]*(")#\1'"$display_e"'\2#'

change_file "$PRESETS" "Updating company name" \
    's#^(application/company_name=")[^"]*(")#\1'"$company_e"'\2#'

change_file "$GODOT_PROJECT" "Setting game title to $display_name" \
    's#^(config/name=")[^"]*(")#\1'"$display_e"'\2#'

update_readme

echo
echo "Checking required Godot project settings:"

# The workflow replaces config/version with the release version on every build.
ensure_setting "$GODOT_PROJECT" "application" "config/version" '"0.0.0"'
ensure_setting "$GODOT_PROJECT" "rendering" "textures/vram_compression/import_etc2_astc" "true"

echo
if [[ "$DRY_RUN" == true ]]; then
    echo "Dry run complete. No files were changed."
else
    echo "Project initialization complete!"
    echo
    echo "Next:"
    echo "  1. Look at what changed:   git status   and   git diff"
    echo "  2. Open the project/ folder in Godot (Import, then pick project/project.godot)."
    echo "  3. Save your work on a branch, so nothing is published yet:"
    echo "       git switch -c first-setup && git add -A && git commit -m \"Set up the project\" && git push -u origin first-setup"
    echo "  4. Follow the rest of docs/getting-started/new-game.md (itch.io key, repository settings, pull request)."
fi
