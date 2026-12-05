# Helper scripts

Small bash scripts. On Windows, run them in **Git Bash**, which comes with
[Git for Windows](https://git-scm.com/downloads/win). Start each command with `bash`, as shown, and run
it from the root folder of the repository.

| Script | Use it to | When | Needs |
| ------ | --------- | ---- | ----- |
| `tools/local-project-setup/run.sh` | Rename a new project: workflow settings, export names, bundle ID, game title, README | Once, right after you create your repository from the template. Never on a game that already exists. | bash, sed, awk |
| `tools/github-repo-setup/setup.sh` | Set repository settings, the `release` environment, its secrets (itch.io, Android, Steam, GOG and the announcement webhook), the `AUTO_PUBLISH` variable, GitHub Pages and an optional `CODEOWNERS` file | Once per repository, after the script above | [GitHub CLI](https://cli.github.com) (`gh auth login`) |
| `tools/local-export/run.sh` | Export the game on your own computer, in the same image the workflow uses | Optional, before you push a change to export presets or plugins | [podman](https://podman.io) or [Docker](https://www.docker.com) |
| `tools/gdscript-format/run.sh` | Format your GDScript files with `gdformat`, leaving addons alone. `--check` only reports. CI runs it with `--check` when `CHECK_GDSCRIPT` is `true`. | Before you commit, if you use the format check | Python and `pip install "gdtoolkit==4.5.0"` |
| `tools/android-keystore/create.sh` | Create the Android signing key and a base64 copy for GitHub | Once, if you build for Android | Java (`keytool`), see [its README](android-keystore/README.md) |

All of them can be stopped safely before they change anything. The first two accept `--dry-run`
to show what they would do. See [Start a new game](../docs/getting-started/new-game.md) and
[Android](../docs/guides/releases.md#android) for how they fit into the setup.
