# Start a new game

The full steps for a game that starts from this template. For the short version, see the [Quick start](../../README.md#quick-start).

Back to the [docs index](../README.md).

## 1. Create the repository on GitHub

1. Open the template repository and choose **Use this template → Create a new repository**.
   (If the page has no such button, the template owner must turn on **Settings → General →
   Template repository**, or run `bash tools/github-repo-setup/setup.sh` and answer `y`.)
2. Pick a name in kebab-case, such as `my-new-game`. This is also the itch.io project slug.
3. Choose public or private. Private repositories use your plan's free Actions minutes: see
   [Caveats and risks](../guides/risks.md).
4. Leave **Include all branches** off. The new repository only needs the template's `main` branch.

## 2. Create the itch.io project

1. Create a new project on itch.io.
2. The **Project URL** must end in the same slug as the repository name. The workflow uploads to
   `<itch-username>/<project-name>`, and the project must already exist for the first upload.
3. Set **Kind of project** to **HTML**.
4. Optional: set **Viewport dimensions** to 1152x648, which matches the template project.
5. Create an API key under itch.io **Settings → API keys**. You need it in step 4.

If several people work on the game, read [Secrets and ownership](../guides/team.md#secrets-and-ownership) before
you choose which itch.io account owns the project and the key.

## 3. Prepare the project on your machine

The helper scripts need **bash**. On Windows, use **Git Bash**, which comes with [Git for Windows](https://git-scm.com/downloads/win):
right-click an empty space in the folder where you keep projects and choose **Open Git Bash here**.
On macOS and Linux, use the normal terminal. If PowerShell or the Command Prompt says `bash` is not found,
use Git Bash or the [manual steps](#no-bash-change-the-files-by-hand).

```bash
git clone https://github.com/<you>/my-new-game.git
cd my-new-game
bash tools/local-project-setup/run.sh --dry-run   # shows every change, changes nothing
bash tools/local-project-setup/run.sh
```

The script asks for the project name, display name, bundle identifier prefix and your itch.io
username. It then updates the workflow, the export presets and file names, the bundle
identifier, the game title and `config/version`. It also replaces this repository's README with a
short one. Check `git diff` afterwards.

Open `project/` in Godot (**Import**, then `project/project.godot`), check the name, and press **F5**.
To try an export in the editor (**Project → Export**), first install the export templates:
**Editor → Manage Export Templates → Download**. This step is optional, because GitHub does the exports for you.
To test the exact exports the workflow will make, run `bash tools/local-export/run.sh`
(it needs podman or docker, and the first run downloads a 2.6 GB image). This is also optional.

### No bash? Change the files by hand

The script edits the files below. To do the same by hand, use a text editor and work in this order:

| File | Find | Change to |
| ---- | ---- | --------- |
| `.github/workflows/ci.yml` | `PROJECT_NAME: "godot-template"` | Your project name, for example `my-first-game` |
| `.github/workflows/ci.yml` | `ITCHIO_USERNAME: "your-itch-username"` | Your itch.io username. Then change `DEPLOY_ITCH: "false"` to `true`. No itch.io? Leave `DEPLOY_ITCH` as it is. |
| `project/project.godot` | `config/name="Godot Template"` | The title of your game |
| `project/export_presets.cfg` | `godot-template` (four export paths ending in `.exe`, `.zip` or `.apk`) | Your project name |
| `project/export_presets.cfg` | `com.example.godot-template` and `com.example.$genname` | Your own reverse domain, for example `com.mystudio.my-first-game` |
| `README.md` | Everything | Your own text |

The `env` block has more switches. `BUILD_WEB`, `BUILD_LINUX`, `BUILD_WINDOWS` and `BUILD_MACOS` leave a platform
out of the builds, and there are also `RELEASE_TYPE`, `DEPLOY_PAGES`, `RUN_TESTS` and `ANNOUNCE`. The defaults
are fine to start with. See [Customising the workflow](../extras/customizing.md).

Use Replace in files in your editor to find `godot-template` everywhere in `project/export_presets.cfg`.
Do not change preset names such as `html` or `windows`.

## 4. Set up the repository

The easy way is the script. It needs the [GitHub CLI](https://cli.github.com) and
`gh auth login` run by someone who administers the repository:

```bash
bash tools/github-repo-setup/setup.sh --dry-run   # prints the commands
bash tools/github-repo-setup/setup.sh
```

The script sets squash-merge only (with the pull request title and description as the commit message),
deletes branches after merge, makes the default Actions token read-only, creates the `release`
environment limited to `main`, stores the itch.io key (and the Android, Steam and GOG secrets and the
announcement webhook, if you want them) in that environment, can turn on GitHub Pages, and sets whether merges
publish automatically. It can also write a `CODEOWNERS` file.

Or do it by hand. Either way, you must set at least the secret and the
[other settings](../guides/settings.md):

1. **Settings → Environments → New environment**, name it `release`. Under **Deployment branches
   and tags** choose **Selected branches and tags** and add `main`.
2. In that environment, click **Add environment secret**. Use the name `BUTLER_API_KEY` and the itch.io API
   key as the value.

## 5. Push and watch

1. Commit and push the changes from step 3 to a branch, and open a pull request. (To open a draft, use the arrow on
   the green button: see [Opening pull requests as drafts](../guides/team.md#opening-pull-requests-as-drafts).)
2. Open the **Actions** tab. The `CI` run should export every platform. Fix any problem here
   before merging. [Troubleshooting](../guides/troubleshooting.md) lists common ones.

   <details>
   <summary>Show what the Actions tab looks like</summary>

   <img src="../images/actions-run-list.png" width="420" alt="The Actions tab with a list of runs">
   </details>
3. Merge the pull request (**Squash and merge**). The run on `main` tags `v0.0.1`, creates a release and uploads to
   itch.io. Check the **Releases** page and your itch.io project.

To try the game from a pull request before you merge, open the run on the **Actions** tab and
download the `exports` artifact at the bottom of the page. A red cross means a step failed. Click the
run, the red job, then the step with the red cross, and read its message. Look the message up in
[Troubleshooting](../guides/troubleshooting.md).

## Your game's licence

The `LICENSE` file is the template's MIT licence, which covers the workflow and scripts. Your game can
have another licence. If you replace the file, keep the template's notice somewhere in the repository,
for example in `docs/LICENSE-template.txt`, because MIT requires it.

## A pull request you did not write

Soon after you create the repository, GitHub's Dependabot may open a pull request called something like
"Bump the actions group". It updates the tools the workflow uses. It is safe to look at, and the build runs on
it like on any pull request. If the **Export** check is green, merge it. If it is red, close it and keep
the old versions, or ask in an issue. The same pull request comes back about once a month.
Releases made from it are normal releases, so merging it with the default settings publishes a new patch version.
If you do not want that, add `[increment:none]` to its title when you merge.

## Without itch.io

Leave `DEPLOY_ITCH` at `"false"`, which is how the template ships. The setup script turns it on only if you give it an itch.io username.
Releases then go only to GitHub: a tag, and a release page with a download for each platform. You do not
need the itch.io key or the `release` environment secret. The web build is in the release as a zip, but
GitHub does not play it for you. To host it yourself, use any static web host or GitHub Pages: see
[Customising the workflow](../extras/customizing.md#publish-the-web-build-on-github-pages). For Steam, see [Steam](../extras/steam.md), and for GOG, see [GOG](../extras/gog.md).
For Google Play, see [Other stores](../extras/other-stores.md).
