# Add this to a game you already have

Use this if your game is already in a repository, with or without history.

Back to the [docs index](../README.md).

Do not run `tools/local-project-setup/run.sh` on an existing game. It renames the project and overwrites the
README and the export presets' names and bundle identifier.

The template works with a project at the repository root (`GODOT_PROJECT_DIR: "."`).

## 1. Work on a branch

```bash
git switch -c add-github-ci
```

The workflow runs on pull requests, so you can test everything before anything can be published.

## 2. Copy the files in

From the template, copy into your repository:

- `.github/workflows/ci.yml` and `.github/actions/godot-prepare/` (both required)
- `.github/dependabot.yml`, `.github/pull_request_template.md` and `.github/ISSUE_TEMPLATE/` (optional)
- `.github/workflows/label-issues.yml`, `.github/workflows/label-pull-requests.yml` and `.github/labeler.yml` (optional; see
  [Automatic labels](../extras/automatic-labels.md))
- `tools/local-export` and `tools/github-repo-setup` (optional)
- `tools/android-keystore` (only if you want Android)
- `.github/scripts` (only if you want [Steam](../extras/steam.md) or [GOG](../extras/gog.md)), and `gog` (only for GOG)
- `tools/gdscript-format` (only if you want the [GDScript format check](../extras/checks-and-tests.md#check-gdscript-formatting))

Do not copy `.git`, `project/`, `README.md`, `LICENSE` or the assets. If you copy
`.gitattributes` or `.gitignore`, merge them with your own instead of replacing them.
Your `.gitignore` must not ignore `export_presets.cfg`, and should ignore `.godot/`, the
exports folder, `*.keystore`, `*.base64` and `.env`.

## 3. Point the workflow at your project

Edit the `env` block at the top of `ci.yml`:

| Value | Set it to |
| ----- | --------- |
| `DEPLOY_ITCH` | `true` to upload to itch.io, `false` (the default) to release only on GitHub |
| `DEPLOY_STEAM` and the `STEAM_*` values | Leave them off unless you sell on Steam: see [Steam](../extras/steam.md) |
| `DEPLOY_GOG` and the `GOG_*` values | Leave them off unless you sell on GOG: see [GOG](../extras/gog.md) |
| `ITCHIO_USERNAME` | Your itch.io username |
| `PROJECT_NAME` | The itch.io project slug and the base name of your export files |
| `GODOT_PROJECT_DIR` | The folder that contains `project.godot`. Use `.` if it is at the repository root. |
| `EXPORTS_DIR` | The folder the presets export into, relative to the repository root |
| `BUILD_ANDROID` | `"true"` only after you have read the [Android](../guides/releases.md#android) section |
| `BUILD_WEB`, `BUILD_LINUX`, `BUILD_WINDOWS`, `BUILD_MACOS` | `"false"` for a platform you do not ship. At least one must stay `"true"`. |

The `env` block has more switches, such as `RELEASE_TYPE`, `DEPLOY_PAGES`, `RUN_TESTS` and `ANNOUNCE`. They are
all off or set to a safe default. See [Customising the workflow](../extras/customizing.md).

Do not move your Godot project into a `project/` folder just to match the template. That breaks
tools and history for no benefit. Set `GODOT_PROJECT_DIR` instead.

## 4. Check your export presets

You must commit `export_presets.cfg`, and the workflow expects these preset names:

`html`, `windows`, `linux`, `macos` and (if enabled) `android`. Names are case-sensitive.

Either rename your presets or edit the workflow to use your names. The names appear in the
**Export web, Linux, Windows and macOS** step and in the file checks that follow it.
Also check these points:

- The export folders do not have to exist. The workflow creates the ones your presets use.
- Each preset's export path ends in the files the workflow looks for:
  `html/index.html`, `linux/<PROJECT_NAME>.zip`, `windows/<PROJECT_NAME>.exe`,
  `macos/<PROJECT_NAME>.zip` and `android/<PROJECT_NAME>.apk`, inside `EXPORTS_DIR`.
  The workflow publishes the whole `windows` folder, so a separate `.pck` or DLLs go with the `.exe`.
  Switch off the platforms you do not ship with the `BUILD_` values in the `env` block: see
  [Switch a platform off](../extras/customizing.md#switch-a-platform-off). A missing export for a platform that is switched on fails the run.
- `config/version` exists under `[application]` in `project.godot`. The build overwrites it
  with the release version, and fails with a message if the line is missing.
- In `project.godot`, `config/features` shows `4.7` (or whichever version you use). The build
  fails when that does not match the Godot version of the image, so use the image tag for **your**
  Godot version: see [Updating Godot](../guides/releases.md#updating-godot-or-the-build-image).
  Opening a project made with an older Godot can re-import assets and change files.

## 5. Match your history

- **Tags.** The next version comes from the highest tag of the form `vX.Y.Z`. If your last
  release is tagged `1.4.0` without the `v`, or has no tag, create the tag first:
  `git tag v1.4.0 <commit>` and `git push origin v1.4.0`. Otherwise the first release is
  `v0.0.1`.
- **itch.io.** Butler versions are only labels, but align them with your tags to avoid
  confusion.
- **Default branch.** The workflow assumes `main`. If yours is `master`, change `branches:
  [main]` under `on:`, the `refs/heads/main` mention in the version step and the
  `commits/main` mention next to it.
- **Other CI.** Disable any old workflow that also exports or uploads, or you will upload twice.
- **Git LFS.** The checkout already fetches LFS files. To move large files you already have into LFS, see
  [Large files and Git LFS](../extras/large-files.md).
- **Submodules.** If the game needs them, add `submodules: recursive` to the checkout
  steps of the `build` and `android-release` jobs.
- **Addons and native code.** The default setup does not work with editor scripts that need a display,
  GDExtension binaries, or C# projects (which need the `mono-` image and different template paths).
  Test first.

## 6. Test locally, then on GitHub

```bash
bash tools/local-export/run.sh
```

If this succeeds, open a pull request and look at the **Actions** tab. Then follow
the steps for a new repository from [step 4](new-game.md#4-set-up-the-repository) (secrets and settings).
Merge only when the pull request run is green.
