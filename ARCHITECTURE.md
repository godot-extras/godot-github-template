# Architecture overview

This document gives a quick, accurate picture of how the template is built, so you can find the right file
and change it safely. It describes the template itself. For how to use it, start with the
[README](README.md) and the [docs index](docs/README.md). Update this file when the structure changes.

## 1. Project structure

```text
.
├── .github/
│   ├── workflows/
│   │   ├── ci.yml                   # The one build and release workflow
│   │   ├── label-issues.yml         # Labels new bug reports and feature requests
│   │   └── label-pull-requests.yml  # Labels pull requests by changed files and release size
│   ├── actions/godot-prepare/       # Composite action: prepares the project inside the Godot container
│   ├── scripts/steam-upload.sh      # Optional Steam upload, called by the Steam job
│   ├── scripts/gog-upload.sh        # Optional GOG upload, called by the GOG job
│   ├── ISSUE_TEMPLATE/              # Issue forms (bug report, feature request) and their config
│   ├── labeler.yml                  # Path-to-label rules for pull requests
│   ├── dependabot.yml               # Monthly, grouped updates for the GitHub Actions used
│   └── pull_request_template.md
├── project/                         # The Godot project (a small sample game). GODOT_PROJECT_DIR points here
│   ├── project.godot
│   ├── export_presets.cfg           # One export preset per platform
│   └── src/, assets/
├── gog/                             # Starting-point GOG project files (windows, linux, macos), used only for GOG uploads
├── exports/                         # Empty export folders (with .gitkeep) that Godot writes into
├── tools/                           # Scripts you run on your own computer
│   ├── local-project-setup/run.sh   # Renames the project and fills in the env block of ci.yml
│   ├── github-repo-setup/setup.sh   # Sets repository options, the release environment, secrets and GitHub Pages with the gh CLI
│   ├── local-export/run.sh          # Exports every platform locally in the same container image
│   ├── android-keystore/create.sh   # Creates the Android release keystore and its base64 copy
│   └── gdscript-format/run.sh       # Runs gdformat, skipping addons; also used by the CI format job
├── artwork/                         # Inkscape SVG templates for the itch.io, Steam and GitHub images
├── docs/                            # User and maintainer documentation, sorted by purpose
│   ├── getting-started/  guides/  extras/  reference/  about/
│   └── images/                      # Screenshots used by the docs
├── .editorconfig  .gitattributes  .gitignore
├── LICENSE                          # MIT, with the notice of the GitLab template this one started from
├── README.md
└── ARCHITECTURE.md                  # This document
```

## 2. High-level system diagram

```text
 Developer ──push / pull request──▶ GitHub repository
                                          │
                                          ▼
                              GitHub Actions: ci.yml
        ┌──────────────┬──────────────────┬───────────────────┐
        ▼              ▼                  ▼                   ▼
    Version        GDScript format    Tests (optional)    (jobs below
  (tag, number,    (optional)               │              wait for these)
   config checks)                           ▼
                                          Export
                                     (Godot container)      Android release
                                            │               build (optional,
                                    artifact "exports"      publishing only)
                                            │
        ┌───────────────┬───────────────┬───┴───────────┬───────────────┬───────────────┐
        ▼               ▼               ▼               ▼               ▼
  GitHub release   itch.io (Butler)   Steam          GOG (Pipeline   GitHub Pages
  (on publish;     (optional)         (steamcmd,     Builder,        (web build,
  can announce)                       optional)      optional)       optional)
```

Pull requests run the Version, format, Tests and Export jobs and stop there. The Export job waits for the Tests
job, so a failing test stops the build and nothing is published. A push to `main`, or a manual run with
**Publish** ticked, also runs the publishing jobs. The labelling workflows are separate and never build anything.

## 3. Core components

### 3.1. The `ci.yml` workflow

- **Purpose:** build every platform that is switched on for each pull request and push, and publish a release from `main`.
- **Configuration:** a single `env` block at the top holds every value you change per game (`PROJECT_NAME`,
  `GODOT_PROJECT_DIR`, `DEPLOY_ITCH`, `DEPLOY_STEAM`, `DEPLOY_GOG`, `BUILD_ANDROID`, `CHECK_GDSCRIPT` and the store settings).
  It also has the platform switches (`BUILD_WEB`, `BUILD_LINUX`, `BUILD_WINDOWS`, `BUILD_MACOS`), `RELEASE_TYPE`
  (release, prerelease or draft), `DEPLOY_PAGES`, `RUN_TESTS`, `ANNOUNCE` (none, discord or slack) and
  `ARTIFACT_RETENTION_DAYS`. Switches are exposed as **Version** job outputs, because a job `if:` cannot read the `env` context.
- **Jobs:**
  - **Version** reads the latest `vX.Y.Z` tag and the `[increment:...]` markers in the commit messages since it,
    decides whether this run publishes, and outputs the version and tag. It also checks the `env` values
    (`RELEASE_TYPE`, `ANNOUNCE`, `ARTIFACT_RETENTION_DAYS`, the platform switches and `DEPLOY_PAGES`) and fails the
    run with a clear message if one is wrong, on pull requests too.
  - **GDScript format** (optional) runs `tools/gdscript-format/run.sh --check` with a pinned `gdtoolkit`.
  - **Tests** (optional, `RUN_TESTS`) runs the GdUnit4 tests. **Export** and **Android release build** wait for it, so
    a failing test skips them and everything after them.
  - **Export** runs in the pinned `barichello/godot-ci` image and exports the platforms that are switched on (web, Linux, Windows
    and macOS, and an Android build signed with the debug key when Android is on and the run does not publish).
  - **Android release build** (optional, publishing only) signs with the release keystore from the `release`
    environment. It is the only job that sees the signing secrets.
  - **Upload to itch.io**, **Upload to Steam** and **Upload to GOG** (optional) use secrets from the `release` environment.
    The GOG job runs GOG's Pipeline Builder, which it downloads from a private address you provide. The Steam and
    GOG scripts stop with an error if a depot ID or project file exists for a platform that is switched off.
  - **GitHub Pages** (optional, `DEPLOY_PAGES`) publishes the web build after a release build. It does not block the GitHub release.
  - **GitHub release** zips the builds, then creates the tag and a release (or pre-release, or draft) on the built
    commit. If `ANNOUNCE` is on and the release is not a draft, it posts the link to a Discord or Slack webhook.
    A failed announcement does not fail the release.
- **Guards:** a placeholder `PROJECT_NAME` blocks publishing; a re-run of an old commit does not publish;
  every upload job, including GitHub Pages, re-checks that the commit is still the tip of `main`; a tag is never moved to
  another commit; a draft release that exists for another commit stops the release job instead of being replaced.
- **Permissions:** the workflow defaults to `contents: read`. Only the release job gets `contents: write`.

### 3.2. The `godot-prepare` composite action

Runs inside the Godot container: makes the export templates visible to the runner's home directory, checks the
Godot version against the project, writes the release version into `project.godot`, imports assets and creates
the export folders. Used by the **Tests**, **Export** and **Android release build** jobs.

### 3.3. Labelling workflows

`label-issues.yml` adds a version label, a platform label, `needs-triage`, and a comment when the reported
version is not the latest release. `label-pull-requests.yml` uses `labeler.yml` for path labels and reads the
release-size marker from the title and description. Both use `pull_request`/`issues` triggers with minimal
permissions, and skip pull requests from forks.

### 3.4. Tools

Shell scripts for your own computer, written for Bash (Git Bash on Windows). They change files in your
working copy or settings in your GitHub repository, and ask before doing so. See [tools/README.md](tools/README.md).

### 3.5. Documentation

Sorted by purpose in `docs/`. The [docs index](docs/README.md) is the entry point. Facts about the workflow live
in the workflow and the guides; keep the two in step when you change either.

## 4. Data stores

There is no database. State lives in:

- **Git tags** named `vX.Y.Z`: the only record of the last release. The next version is derived from them.
- **The `exports` and `exports-android` artifacts:** the build output passed between jobs, kept for 14 days by default
  (`ARTIFACT_RETENTION_DAYS`, 1 to 90).
- **GitHub secrets and variables:** `AUTO_PUBLISH` (variable) and the store, signing and announcement
  (`ANNOUNCE_WEBHOOK_URL`) secrets in the `release` environment.

## 5. External integrations

| Service | Purpose | Method |
| ------- | ------- | ------ |
| `barichello/godot-ci` (Docker Hub) | Godot, export templates, Butler and the Android SDK | Container image, pinned by version and digest |
| itch.io | Hosts the playable web build and downloads | Butler, with `BUTLER_API_KEY` |
| Steam | Optional store upload | `steamcmd`, with a saved login |
| GOG | Optional store upload | GOG GALAXY Pipeline Builder, with an upload account and a client secret |
| GitHub Pages | Optional web build hosting (`DEPLOY_PAGES`), see [Customising](docs/extras/customizing.md) | Extra job, with `pages: write` |
| Discord, Slack | Optional release announcement (`ANNOUNCE`), see [Customising](docs/extras/customizing.md) | Webhook, with `ANNOUNCE_WEBHOOK_URL` |
| Dependabot | Keeps the pinned actions current | Monthly grouped pull requests |

## 6. Deployment and infrastructure

- **Runners:** GitHub-hosted `ubuntu-24.04`. No servers of your own.
- **CI/CD:** GitHub Actions, one workflow. Releases are GitHub Releases plus the optional stores.
- **Monitoring:** the Actions tab and the run summaries. The Version job writes a short summary of the decision it made.

## 7. Security considerations

- **Secrets** are environment secrets in `release`, so pull request runs cannot read them. The Android signing
  key exists only in the **Android release build** job, in a temporary file that is deleted at the end. The
  announcement webhook is read only by the release job. The **GitHub Pages** job has its own `pages: write` and
  `id-token: write` permissions and no other secrets.
- **Config checks:** the **Version** job rejects wrong `env` values, so a typo fails on the first pull request and
  not after a merge.
- **Commit messages and titles** are only read by `git` and `grep`, never run as shell code.
- **Pinned inputs:** the Godot image is pinned by digest; Python tools are pinned by version; actions use
  major versions that Dependabot updates.
- **Forks:** pull requests from forks run without secrets, and the labelling workflows skip them.
- **Keys on disk:** `*.keystore`, `*.jks`, `*.p12` and `*.base64` are git-ignored in `tools/android-keystore/`.
- More in [Risks](docs/guides/risks.md) and [Recovery](docs/guides/recovery.md).

## 8. Development and testing environment

- **Run the project:** open `project/project.godot` in Godot 4.7.x (standard build, not .NET).
- **Export locally:** `bash tools/local-export/run.sh` (needs Docker or Podman).
- **Check changes to the workflow or scripts:** `actionlint` for workflows and `shellcheck` for shell scripts.
- **Check the docs:** every relative link and anchor must resolve, and files use LF line endings.
- **Game tests:** the template runs GdUnit4 tests before the build when `RUN_TESTS` is `true`. [Checks and tests](docs/extras/checks-and-tests.md)
  describes it, Godot Doctor and the optional GDScript format job.
- Read [For people who maintain the template](docs/about/maintainers.md) before changing the workflow.

## 9. Future considerations

- Update the pinned Godot image when a new Godot release is wanted. Do it in its own pull request.
- The template does not sign Windows or macOS builds, or publish to Apple, Google or Microsoft stores. The
  [other stores](docs/extras/other-stores.md) page explains what that would take.
- Keep the template in step with GitHub changes, such as plan limits and action versions.

## 10. Project identification

- **Project name:** Godot GitHub template
- **Repository URL:** set this to the address where you publish the template.
- **Maintainers:** see [maintainers](docs/about/maintainers.md).
- **Date of last update:** 2026-12-05

## 11. Glossary

See the [glossary](docs/reference/glossary.md). Terms used above:

- **Publish:** make a tag and a GitHub release, and upload to any store you switched on.
- **Environment (`release`):** a GitHub setting that holds the secrets for publishing and limits which branches
  can use them.
- **Butler:** itch.io's command-line upload tool.
