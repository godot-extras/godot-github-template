# Customising the workflow

The changes people ask for most. Most of them are a switch in the `env` block of `.github/workflows/ci.yml`.
A few are a small edit to the workflow.

Back to the [docs index](../README.md).

Open a pull request for every change, so the builds check it before it can release anything. Recipes that
add a check or test job are on a separate page, [Checks and tests](checks-and-tests.md). The release type
(`RELEASE_TYPE`) is explained in [Releases](../guides/releases.md#release-types).

Most sections here are switches in the `env` block. Values are quoted strings, such as
`"true"` or `"false"`. The Version job checks them, and it fails the run with a clear message if a value is wrong
(on pull requests too), so a typo shows up on the first pull request.

On this page:

- [Switch a platform off](#switch-a-platform-off)
- [Build fewer platforms on pull requests](#build-fewer-platforms-on-pull-requests)
- [Keep builds for longer or shorter](#keep-builds-for-longer-or-shorter)
- [Change the itch.io channel names](#change-the-itchio-channel-names)
- [Announce a release on Discord or Slack](#announce-a-release-on-discord-or-slack)
- [Publish the web build on GitHub Pages](#publish-the-web-build-on-github-pages)
- [Build every night](#build-every-night)
- [Pin the actions to exact versions](#pin-the-actions-to-exact-versions)
- [Sign the Windows build](#sign-the-windows-build) (an outline only)

Try a recipe on a branch and read the run before you merge it.

## Switch a platform off

Set `BUILD_WEB`, `BUILD_LINUX`, `BUILD_WINDOWS` or `BUILD_MACOS` to `"false"` in the `env` block. The platform
is then left out of the builds, the GitHub release files and the itch.io pushes. For example, a game with no
macOS build:

```yaml
  BUILD_MACOS: "false"
```

Things to know:

- At least one of the four must stay `"true"`. If all four are `"false"`, the Version job fails the run.
- You can leave the preset in `export_presets.cfg`, because nothing uses it.
- Android has its own switch, `BUILD_ANDROID`, which is not changed by this.
- `DEPLOY_PAGES` needs `BUILD_WEB`. See [Publish the web build on GitHub Pages](#publish-the-web-build-on-github-pages).
- Steam and GOG have no build for a platform that is switched off. If a Steam depot ID is set, or a GOG project
  file exists, for that platform, the upload stops with a clear error. Leave the depot ID empty or delete the
  project file, see [Steam](steam.md) and [GOG](gog.md).

## Build fewer platforms on pull requests

Exports use build minutes, and they make up most of a run. This recipe builds fewer platforms for pull requests,
and all of them on `main`. The drawback is that a problem on a skipped platform shows up after the merge
instead of before it. It saves build minutes, and more on a real game.

Use the same switches. Workflow-level `env` may use the `github` context, so in the `env` block set each platform
you want to skip on pull requests like this:

```yaml
  BUILD_WINDOWS: ${{ github.event_name == 'pull_request' && 'false' || 'true' }}
  BUILD_MACOS: ${{ github.event_name == 'pull_request' && 'false' || 'true' }}
```

This builds only the web and Linux exports on a pull request. A release run is a push or a manual run, not a
pull request, so it still builds everything. Keep at least one platform on for pull requests, because the Version job fails the run when all four are `"false"`.
If you use `DEPLOY_PAGES`, keep `BUILD_WEB` on for pull requests too, because the Version job checks that pair on every run.

## Keep builds for longer or shorter

Builds from each run are kept for 14 days. To change this, set `ARTIFACT_RETENTION_DAYS` in the `env` block to a
whole number from 1 to 90. It applies to the `exports` and `exports-android` artifacts. A longer
period uses more storage, see [Caveats and risks](../guides/risks.md).

## Change the itch.io channel names

The channels are named in the `butler push` lines: `html`, `linux`, `mac`, `windows` and `android`. itch.io
uses some names to label the platform of a download, see Butler's [pushing page](https://itch.io/docs/butler/pushing.html),
so keep them unless you have a reason. A renamed channel is a new channel, and the old one stays.

## Announce a release on Discord or Slack

Set `ANNOUNCE` in the `env` block to `"discord"` or `"slack"`. `"none"` turns it off, and it is the default.

1. Create a webhook. In Discord: **Server settings → Integrations → Webhooks**. In Slack: create an incoming
   webhook for your workspace.
2. In GitHub, add its address as an environment secret named `ANNOUNCE_WEBHOOK_URL` in the `release`
   environment (**Settings → Environments → release**). `tools/github-repo-setup/setup.sh` can do this for you.

A step at the end of the **GitHub release** job then posts `New release <tag> of <PROJECT_NAME>: <release link>`
to the webhook. Discord receives `{"content": ...}` and Slack receives `{"text": ...}`.

- A draft release is not announced, see [Releases](../guides/releases.md#release-types).
- If the secret is missing, the step shows a warning and does nothing.
- A failed announcement does not fail the release.
- Keep the webhook address secret, because anyone who has it can post to the channel.

## Publish the web build on GitHub Pages

itch.io already hosts the web build. If you also want it on your own address, set `DEPLOY_PAGES` to `"true"`
in the `env` block.

1. In **Settings → Pages**, set the source to **GitHub Actions**. `tools/github-repo-setup/setup.sh` can turn
   this on for you.
2. GitHub Pages is free for public repositories. A private repository needs a paid plan, see
   [Is GitHub right for me?](../getting-started/is-github-right-for-me.md).
3. Keep `BUILD_WEB` set to `"true"`. The Version job fails the run if `DEPLOY_PAGES` is on and the web build is off.

After a release build, a **GitHub Pages** job publishes the web build (`exports/html`). It has the same guard
as the store jobs: a re-run of a commit that is no longer the tip of `main` is stopped, so an old build cannot
replace a newer one. It does not block the GitHub release. If a deployment fails or times out, re-run the job.

GitHub Pages cannot set response headers, so it works only with the single-thread web export that the template
uses, see [Web export](web-export.md).

## Build every night

To build on a schedule, even when nobody pushes, add a trigger under `on:` in `ci.yml`:

```yaml
  schedule:
    - cron: "0 3 * * *"
```

GitHub can delay scheduled runs, so a schedule may start late.

The schedule runs at 03:00 UTC on the default branch only. A scheduled run builds but never releases, because only
pushes and manual runs publish. GitHub can switch off scheduled workflows in a repository with no recent
activity, see [Disabling and enabling a workflow](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/disable-and-enable-workflows).

## Pin the actions to exact versions

The workflow names actions by major version (`actions/checkout@v7`). For stricter control, use the commit
SHA. With the GitHub CLI:

```bash
gh api repos/actions/checkout/commits/v7 --jq .sha
```

Then write `uses: actions/checkout@<sha> # v7`. Do this for each action. Dependabot will still propose
updates.

## Sign the Windows build

Godot can sign the Windows export itself with `osslsigncode`, which is in the build image. The certificate
is a secret, so signing must happen in a job that can read the `release` environment, not in the normal
`Export` job. In outline:

1. Get a code signing certificate. Store it (base64) and its password as environment secrets.
2. Follow [Godot's Windows signing page](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html):
   enable code signing in the Windows preset, and use the `GODOT_WINDOWS_CODESIGN_IDENTITY`,
   `GODOT_WINDOWS_CODESIGN_IDENTITY_TYPE` and `GODOT_WINDOWS_CODESIGN_PASSWORD` environment variables.
3. Export Windows in its own release-only job, like the `android-release` job. Keep Windows out of the
   normal export on releases.

This is the largest change in this list. A signed build may still show a Windows SmartScreen warning until
the certificate has built a reputation. Check what your certificate type does.
