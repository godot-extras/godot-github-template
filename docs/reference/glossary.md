# Glossary

Short explanations of the words used in this template. You do not need to learn them all first.

## Git and GitHub

- **Repository (repo):** A project folder that remembers every change, kept on GitHub and on your
  computer.
- **Template:** A repository you copy to start a new one. **Use this template** makes your copy.
- **Clone:** Copy a repository from GitHub to your computer.
- **Commit:** A saved set of changes with a message that says what you did.
- **Branch:** A separate line of work. You change a branch, so the main game stays safe.
- **`main`:** The branch that holds the finished game. Merging into it creates a release.
- **Push:** Send your commits from your computer to GitHub.
- **Pull request (PR):** A request to merge your branch into `main`. Others can review it, and the
  builds run on it before you merge.
- **Draft pull request:** A pull request you mark as not ready. The builds wait until you click
  **Ready for review**.
- **Squash and merge:** Merge a pull request as a single commit. The pull request title and description
  become the commit message, which is how you choose the release size.
- **Tag:** A name such as `v1.2.3` attached to one commit. Each release has one.
- **Release:** A page on GitHub with a version number, a description and downloads.
- **Git Bash:** A terminal that comes with Git for Windows. The helper scripts run in it.
- **Git LFS:** An add-on to Git for big files such as images and music.

## GitHub Actions (the automatic builds)

- **GitHub Actions:** GitHub's service that runs your build instructions on its own computers.
- **Workflow:** The build instructions. Here it is the file `.github/workflows/ci.yml`.
- **Job:** One part of a workflow, such as **Export** or **Upload to itch.io**.
- **Run:** One time the workflow ran. Each run is listed on the **Actions** tab.
- **Artifact:** A file a run keeps for a while. The builds from each run are an artifact called
  `exports`.
- **Secret:** A value such as a password that GitHub stores for the workflow and never shows.
- **Environment:** A settings area on GitHub with its own secrets and rules. This template uses
  one called `release`, so that only builds of `main` can read the secrets. See [Plans and private repositories](../guides/settings.md#plans-and-private-repositories) for what a private repository allows.
- **Variable:** Like a secret, but not hidden. `AUTO_PUBLISH` is one.
- **Container image:** A ready-made computer setup. This template uses one that already contains
  Godot, so GitHub does not have to install it each time.
- **Digest:** A long code (`sha256:...`) that identifies exactly one version of a container image.
- **Dependabot:** A GitHub helper that opens pull requests to update the tools the workflow uses.
  Check that the builds are green, then merge them.
- **Label:** A coloured tag on an issue or pull request, such as `bug` or `version: v1.2.4`. See [Automatic labels](../extras/automatic-labels.md).
- **Issue form:** A fill-in form for a new issue, with required fields. The template has one for bugs and one for ideas.
- **Merge queue:** A line that pull requests wait in, so each one is built on top of the latest `main` before it merges. See [Protecting main](../guides/protect-main.md).
- **Ruleset:** A set of rules for a branch, such as required reviews or checks. See [Protecting main](../guides/protect-main.md).
- **Auto-merge:** A setting that lets a pull request merge by itself when its checks pass. A merge queue needs it.

## Hosts and plans

- **Host:** The website or server that stores your repository and runs the builds. This template uses
  GitHub. GitLab, Forgejo and Codeberg are others, see [Is GitHub right for me?](../getting-started/is-github-right-for-me.md).
- **Public and private repository:** Anyone can read a public repository. Only people you invite can read
  a private one. Some features and limits depend on which you use.
- **Plan:** What you pay for on a host, such as GitHub Free, Pro, Team or Enterprise.
- **Fork:** Your own copy of someone else's repository, used to propose changes to it.
- **Runner:** The computer that runs a build. Hosts provide them, or you can run your own
  (a self-hosted runner).
- **Compute minutes:** The amount of build time a plan includes each month.
- **GitLab, Forgejo, Codeberg:** Other hosts. Forgejo is software you can run yourself, and Codeberg is
  a host that runs it for open-source projects.
- **Woodpecker CI:** An open-source build system that Codeberg offers, and that Forgejo can use.

## Godot

- **Export:** Turning your game into a program that runs without the editor.
- **Export preset:** A saved set of export settings for one platform. They are stored in
  `project/export_presets.cfg`. This template expects `html`, `windows`, `linux`, `macos` and
  `android`.
- **Export templates:** Files Godot needs to export. Install them in the editor with
  **Editor → Manage Export Templates**. The automatic builds already have them.
- **Compatibility renderer:** The Godot graphics mode that works on the web and on older devices. The web export needs it.
- **Addon (plugin):** Extra code you copy into `project/addons/`, such as GdUnit4 or Godot Doctor.
- **Headless:** Running Godot without a window, which is how the automatic builds export.
- **Linting and formatting:** A linter looks for mistakes, and a formatter fixes spacing and layout. `gdformat` and `gdlint` do this for GDScript.

## Releases and itch.io

- **Semantic version:** A version number `MAJOR.MINOR.PATCH`, such as `1.2.3`. See
  [semver.org](https://semver.org/).
- **Patch, minor, major release:** A small fix, a new feature, or a big change, in that order.
- **itch.io:** A website where people play and download games.
- **Butler:** itch.io's upload tool. The workflow uses it.
- **Channel:** One download variant of an itch.io game, such as `windows` or `html`.
- **API key:** A password that lets a tool, here Butler, act for your itch.io account.

## Stores and platforms

- **APK:** An Android app file you can install directly. The template builds one.
- **AAB (Android App Bundle):** The file format Google Play wants for new apps. The template does not build one.
- **Steamworks:** Valve's website and tools for publishing a game on Steam.
- **Depot:** On Steam, one set of files that Steam delivers, usually one per operating system.
- **steamcmd:** Valve's command line tool for uploading builds to Steam.
