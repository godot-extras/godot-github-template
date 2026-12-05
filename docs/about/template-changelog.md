# Template changelog

What changed in the template itself, not in your game. Use this page when you copy updates into a game made from
the template, see [Getting changes from the template later](../guides/how-it-works.md#getting-changes-from-the-template-later).

Back to the [docs index](../README.md).

The template is not versioned with tags. Entries are dated, newest first. All entries so far are from
2026-12-05.

## 2026-12-05: later changes

**New**
- Platform switches `BUILD_WEB`, `BUILD_LINUX`, `BUILD_WINDOWS` and `BUILD_MACOS`. A platform that is off is left
  out of the builds, the GitHub release files and the itch.io pushes, see
  [Switch a platform off](../extras/customizing.md#switch-a-platform-off).
- `RELEASE_TYPE`: make a release, a pre-release or a draft, see [Release types](../guides/releases.md#release-types).
- `DEPLOY_PAGES`: a **GitHub Pages** job that publishes the web build, see
  [Customising](../extras/customizing.md#publish-the-web-build-on-github-pages).
- `RUN_TESTS`: a **Tests** job that runs GdUnit4 before the build. A failing test skips Export and everything after
  it, see [Checks and tests](../extras/checks-and-tests.md#run-tests-before-the-build).
- `ANNOUNCE`: post the release link to a Discord or Slack webhook (secret `ANNOUNCE_WEBHOOK_URL`), see
  [Customising](../extras/customizing.md#announce-a-release-on-discord-or-slack).
- `ARTIFACT_RETENTION_DAYS`: how long GitHub keeps the build artifacts.
- `tools/github-repo-setup/setup.sh` can now also set the GOG secrets and the `ANNOUNCE_WEBHOOK_URL` secret, and turn
  on GitHub Pages with GitHub Actions as the source.
- Optional GOG upload (`DEPLOY_GOG`), with `.github/scripts/gog-upload.sh` and starting-point project files in
  `gog/`, see [GOG](../extras/gog.md).

**Config checks**
- The Version job checks `RELEASE_TYPE`, `ANNOUNCE`, `ARTIFACT_RETENTION_DAYS`, the platform switches and
  `DEPLOY_PAGES`, and fails the run with a clear message if a value is wrong. This also happens on pull requests.
- The Steam and GOG scripts stop with a clear error if a depot ID or project file exists for a platform that is
  switched off.
- The **GitHub Pages** job refuses to publish a re-run of a commit that is no longer the tip of `main`, like the store jobs.
- The release job stops with a message if a draft for the same version exists for another commit.

**Changed docs**
- The recipes for removing a platform, build retention, Discord announcements and GitHub Pages are now short
  sections about the switches in [Customising](../extras/customizing.md). The GdUnit4 recipe is now the `RUN_TESTS`
  switch.

**Documentation**
- Added Inkscape SVG templates for the itch.io, Steam and GitHub images in `artwork/`, with separate itch.io logos for
  light and dark pages.
- Added `ARCHITECTURE.md`, a map of the files, jobs and components.
- Checked the third-party facts against official sources. Corrected: draft pull requests are not available in
  private repositories on GitHub Free, the fork approval setting name, merge queue on Enterprise Cloud, which
  workflows GitHub disables after 60 days, the Android SDK comparison, the Dependabot plan wording, a dead
  Steam link, and the source of the itch.io image sizes.

**Fixes from an independent review**
- Re-running only the failed jobs can no longer publish an old commit over a newer one: the itch.io, Steam
  and release jobs check that the commit is still the tip of `main`.
- Steam now waits for the Android release build, so it cannot go live when Android signing failed.
- The first release (no tag yet) reads the markers in every commit, not just the last one.
- A pull request with `[increment:none]` and another marker is labelled `release: none`, as the release logic does.
- `tools/android-keystore/create.sh` accepts only a `.keystore` name, ignores `.jks` and `.p12` too, and works on macOS.
- The setup script refuses a bundle identifier prefix with a hyphen, which Android does not allow.
- The recovery page now explains how to change the password inside the keystore.

**Screenshots**
- Added six screenshots in `docs/images/` to the README and the guides (run list, passed and failed runs,
  release page, issue labels, pull request labels).

**Other fixes**

- The release job's tag check failed when the tag did not exist yet.
- The first run of a new repository released an unconfigured build. Nothing is published now while
  `PROJECT_NAME` is still `godot-template`.
- A wrong `GODOT_PROJECT_DIR` now gives a clear error message.
- The GdUnit4 recipe needed `--headless --ignoreHeadlessMode` and an `exclude_filter` for the addon.
- The docs on environments in private repositories now give GitHub's documented position and tell you to check your plan.
- The pull request template pointed to a README section that a new game's README does not have.

**New, optional, and off by default unless noted**

- **Steam upload** (`DEPLOY_STEAM`), see [Steam](../extras/steam.md).
- **GDScript format check** (`CHECK_GDSCRIPT`) and `tools/gdscript-format/run.sh`, which leaves addons out so CI
  and your computer check the same files, see [Checks and tests](../extras/checks-and-tests.md).
- **Automatic labels** on issues and pull requests, and an issue type on the issue forms (on once you copy the
  files), see [Automatic labels](../extras/automatic-labels.md).
- **Recipes**: Godot Doctor, GdUnit4 (corrected), GitHub Pages, Discord and others in
  [Customising](../extras/customizing.md) and [Checks and tests](../extras/checks-and-tests.md).
- **Merge queue** instructions, see [Protecting main](../guides/protect-main.md). `setup.sh` now asks whether to allow
  auto-merge, which a queue needs.

**Changed**

- `DEPLOY_ITCH` is `"false"` by default. `run.sh` turns it on when you give it an itch.io username.
- The template repository itself is not built on pushes.
- Actions updated to `checkout@v7`, `upload-artifact@v7` and `download-artifact@v8`. Dependabot groups its
  updates into one pull request a month.
- `setup.sh` says what it will do, is quieter and lists the settings that are still manual.
- Docs: new pages for [checks and tests](../extras/checks-and-tests.md),
  [automatic labels](../extras/automatic-labels.md), [protecting main](../guides/protect-main.md) and
  [using another host](../getting-started/other-hosts.md), split out of longer pages. New notes cover the `gh`
  certificate error, the Dependabot pull request on a new repository and opening a draft pull request.

## 2026-12-05: first version

A GitHub Actions template for Godot 4.7, started as a port of
[James Pryor's GitLab template](https://gitlab.com/geekwagon/shared/godot-template) (MIT).

**Workflow**

- Version, export, Android release, itch.io upload and GitHub release jobs in `.github/workflows/ci.yml`.
- Shared steps in the local action `.github/actions/godot-prepare`, including a check that the project's
  Godot version matches the build image.
- Pull requests build all platforms without secrets. Draft pull requests are skipped.
- Pushes to `main` release, unless `[increment:none]`, `AUTO_PUBLISH=false` or a placeholder applies. A manual run
  with **Publish** also releases.
- Semantic versions from commit markers, read from every commit since the last tag.
- Secrets in a `release` environment limited to `main`; signing in a separate job.
- Public `barichello/godot-ci:4.7.2` image, pinned by digest.
- `DEPLOY_ITCH` switch for releasing only on GitHub.

**Tools**

- `tools/local-project-setup/run.sh`, `tools/github-repo-setup/setup.sh`, `tools/local-export/run.sh` and
  `tools/android-keystore/create.sh`.

**Project**

- An empty 2D Godot project with export presets for web, Linux, Windows, macOS and Android.

**Docs**

- Quick start, task pages, glossary, FAQ, recovery, customising recipes, web export notes, notes on other
  stores, large files, community files, a hosting comparison and design decisions.
