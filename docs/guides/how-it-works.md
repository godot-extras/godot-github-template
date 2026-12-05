# How the workflow works

What runs, when it runs and what it produces.

Back to the [docs index](../README.md).

The workflow is `.github/workflows/ci.yml`. The local action `.github/actions/godot-prepare` holds the
steps that prepare a Godot project. The jobs are:

```mermaid
flowchart TD
    trigger(["Pull request, push to main<br/>or manual run"]):::step --> version["Version<br/>picks the version and<br/>decides whether to publish"]:::build
    version --> tests["Tests<br/>GdUnit4, only if RUN_TESTS is on"]:::build
    tests --> export["Export<br/>web, Linux, Windows, macOS<br/>(and Android, debug key)"]:::build
    export --> out{"Publishing<br/>this run?"}:::gate
    out -- "no" --> kept["Builds kept as an<br/>artifact (14 days<br/>by default)"]:::stop
    out -- "yes" --> envbox
    version -. "release, Android on" .-> android
    tests -.-> android
    android -.-> itch
    android -.-> release
    export -.-> steam
    export -.-> gog
    export -.-> pages["GitHub Pages<br/>(if on)"]:::publish
    subgraph envbox ["Run in the release environment"]
        android["Android release build<br/>signed with your key"]:::publish
        itch["Upload to itch.io<br/>(if on)"]:::publish
        steam["Upload to Steam<br/>(if on)"]:::publish
        gog["Upload to GOG<br/>(if on)"]:::publish
        release["GitHub release<br/>and tag"]:::publish
    end
    class envbox zone
    classDef step fill:#cfe2ff,stroke:#2f6fdc,color:#0b2447
    classDef build fill:#ffe8a3,stroke:#c28a00,color:#3d2c00
    classDef publish fill:#c9f0d3,stroke:#2e9e57,color:#0b3320
    classDef gate fill:#e3d7ff,stroke:#7a56d6,color:#24104f
    classDef stop fill:#e5e7eb,stroke:#6b7280,color:#1f2937
    classDef secret fill:#ffd6d6,stroke:#d33333,color:#4a0d0d
    classDef zone fill:transparent,stroke:#8a8f98,stroke-dasharray:5 4
```

| Job | Runs on | What it does |
| --- | ------- | ------------ |
| Version | Every run | Reads the latest `vX.Y.Z` tag and works out the next version. It also checks the values in the `env` block and fails the run with a clear message if one is wrong. |
| Tests | Every run, if `RUN_TESTS` is `true` | Runs the GdUnit4 tests. If they fail, Export and everything after it is skipped. See [Checks and tests](../extras/checks-and-tests.md#run-tests-before-the-build). |
| Export | Every run | Exports the platforms that are switched on (web, Linux, Windows and macOS, and Android with the debug key if switched on) and uploads them as one artifact. The artifact is kept for `ARTIFACT_RETENTION_DAYS` days. |
| Android release build | Releases, if Android is on | Exports Android with your signing key. It is the only job that can read that key. |
| GDScript format | Every run, if `CHECK_GDSCRIPT` is `true` | Checks that GDScript files are formatted, with `tools/gdscript-format/run.sh --check`. A failure does not stop the build. See [Customising](../extras/checks-and-tests.md#check-gdscript-formatting). |
| Upload to itch.io | Releases, if `DEPLOY_ITCH` is `true` | Pushes each platform that is switched on to its own itch.io channel with Butler. |
| Upload to Steam | Releases, if `DEPLOY_STEAM` is `true` | Uploads the Windows, Linux and macOS builds with Valve's `steamcmd`. See [Steam](../extras/steam.md). |
| Upload to GOG | Releases, if `DEPLOY_GOG` is `true` | Uploads the Windows, Linux and macOS builds with GOG's Pipeline Builder. See [GOG](../extras/gog.md). |
| GitHub Pages | Releases, if `DEPLOY_PAGES` is `true` | Publishes the web build. It does not block the GitHub release. See [Customising](../extras/customizing.md#publish-the-web-build-on-github-pages). |
| GitHub release | Releases | Creates the tag and a release with the builds attached, as a release, pre-release or draft (`RELEASE_TYPE`, see [Releases](releases.md#release-types)). If `ANNOUNCE` is on, it also posts the release link to Discord or Slack. |

A run that passed, and the release it made:

<details>
<summary>Show a passed run</summary>

<img src="../images/run-passed.png" width="420" alt="A passed run: the job graph with the skipped release jobs, and the exports artifact">
</details>

<details>
<summary>Show a release page</summary>

<img src="../images/release-page.png" width="420" alt="A release page with the version, what changed and a download for each platform">
</details>

The workflow starts on:

- **A pull request** that is not a draft: it exports everything that is switched on, publishes nothing and uses no secrets.
  A draft pull request is built when you mark it ready for review.
- **A push to `main`**: it exports, then publishes. It does not publish if the commit says `[increment:none]`
  or if automatic publishing is switched off, see [Releasing](team.md#releasing).
- **A manual run** (Actions tab, **Run workflow**): it exports. If the run is on `main` and you tick
  **Publish**, it also releases.
- **A merge queue**, if you turn one on: it exports only.

To change what the workflow does, see [Customising the workflow](../extras/customizing.md). For the reasons behind
its design, see [Design decisions](../about/design-decisions.md).

## What is in the repository

| Path | What it is |
| ---- | ---------- |
| `project/` | Your game. `project.godot` is the Godot project, `export_presets.cfg` holds the export settings for each platform. |
| `.github/workflows/ci.yml` | The build and release instructions. The `env` block at the top holds the settings you change, including the platform switches (`BUILD_WEB`, `BUILD_LINUX`, `BUILD_WINDOWS`, `BUILD_MACOS`), `RELEASE_TYPE`, `DEPLOY_PAGES`, `RUN_TESTS`, `ANNOUNCE` and `ARTIFACT_RETENTION_DAYS`, see [Customising](../extras/customizing.md). |
| `.github/actions/godot-prepare/` | Steps shared by the build jobs: export templates, version check, version number, import. |
| `.github/workflows/label-issues.yml` | Optional. Labels bug reports with the game version and platform, flags old versions, and marks new issues `needs-triage`. |
| `.github/workflows/label-pull-requests.yml`, `.github/labeler.yml` | Optional. Labels pull requests by the files they change and by the `[increment:...]` marker. |
| `.github/scripts/steam-upload.sh` | The script the Steam upload job runs. |
| `.github/scripts/gog-upload.sh`, `gog/` | The script the GOG upload job runs, and the project files it uses. |
| `.github/pull_request_template.md`, `.github/ISSUE_TEMPLATE/` | The text a new pull request starts with, and the bug report and idea forms. |
| `.github/dependabot.yml` | Asks GitHub to propose updates to the actions the workflow uses, in one pull request a month. |
| `exports/` | Where builds are written. Git ignores what is inside. |
| `tools/` | Helper scripts, see [tools/README.md](../../tools/README.md). |
| `docs/` | These pages. |
| `.gitattributes`, `.gitignore`, `.editorconfig` | Line endings, files Git ignores, editor settings. `.gitattributes` also has a commented block for Git LFS. |
| `LICENSE` | The template's MIT licence, see [your game's licence](../getting-started/new-game.md#your-games-licence). |

## Getting changes from the template later

Your repository is a copy, so it does not follow the template. To take an improvement, compare the
files yourself and copy what you want.

- **Safe to replace with the template's version**: `.github/workflows/ci.yml`, `.github/actions/godot-prepare/`
  and the scripts in `tools/`. After replacing `ci.yml`, put your settings back in its `env` block.
- **Do not replace**: `project/`, your `README.md`, your `LICENSE` choice, and any settings you changed.
- Open a pull request for the change, so the builds check the result before it can release anything.
- Read the template's pages to see what changed. Also check the `image:` digest: use the newest one you
  have checked yourself, not necessarily the one in the template.
