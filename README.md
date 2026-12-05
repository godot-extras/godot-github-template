# Godot GitHub Template

![Godot](https://img.shields.io/badge/Godot-4.7.2-478CBF?logo=godot-engine&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

A starting point for a Godot 4.7 game on GitHub. Each time you merge a change, GitHub builds your game
for the web, Linux, Windows and macOS (and Android, if you want) and publishes a versioned release with a
download for every platform. You do not need to install or run anything for that. You write the game, and
GitHub does the rest.

## What you get

- **Builds on every pull request.** You see a green tick or a red cross before you merge, and you can download the
  build to try it.
- **Automatic versions and releases.** Each merge to `main` makes a tag and a GitHub release. Put
  `[increment:minor]` in the pull request title to choose the size of the release.
- **Optional uploads.** Send each release to [itch.io](docs/getting-started/new-game.md),
  [Steam](docs/extras/steam.md) or [GOG](docs/extras/gog.md), or publish the web build on
  [GitHub Pages](docs/extras/customizing.md#publish-the-web-build-on-github-pages).
- **Signed Android builds.** Optional. The signing key is only available to releases from `main`.
- **Safe by default.** Pull requests and forks cannot read your secrets, cannot publish, and an old re-run
  cannot overwrite a newer release.
- **Optional checks.** [GDScript formatting, GdUnit4 tests](docs/extras/checks-and-tests.md) and
  [automatic labels](docs/extras/automatic-labels.md) for issues and pull requests.
- **Switches, not edits.** Turn platforms on or off, publish drafts or pre-releases, announce releases on Discord or
  Slack, and change how long builds are kept. See [Customising](docs/extras/customizing.md).
- **Helpers.** Setup scripts, a local export script, issue forms, a pull request template and
  [Inkscape templates](artwork/README.md) for the store images.

> **Note:** The Steam and GOG deployment jobs are untested. Try them with a test setup before you rely on them.

## How it works

```mermaid
flowchart LR
    dev["You change the game<br/>on a branch"]:::step --> pr["Open a<br/>pull request"]:::step
    pr --> build["GitHub builds the game<br/>for every platform"]:::build
    build --> check{"Green tick?"}:::gate
    check -- "no" --> fix["Read the message,<br/>fix it and push again"]:::stop
    fix --> build
    check -- "yes" --> merge["Merge the<br/>pull request"]:::step
    merge --> release["New version and<br/>GitHub release"]:::publish
    merge --> stores["Optional uploads<br/>(itch.io, Steam, GOG, Pages)"]:::publish
    classDef step fill:#cfe2ff,stroke:#2f6fdc,color:#0b2447
    classDef build fill:#ffe8a3,stroke:#c28a00,color:#3d2c00
    classDef publish fill:#c9f0d3,stroke:#2e9e57,color:#0b3320
    classDef gate fill:#e3d7ff,stroke:#7a56d6,color:#24104f
    classDef stop fill:#e5e7eb,stroke:#6b7280,color:#1f2937
```

The workflow is one file, `.github/workflows/ci.yml`. Its settings are at the top of the file. For the details,
see [How it works](docs/guides/how-it-works.md).

## What you need

| You need | Why | Notes |
| -------- | --- | ----- |
| A [GitHub](https://github.com) account | Hosts your game and runs the builds | Free is enough. A private repository has limits: see [Is GitHub right for me?](docs/getting-started/is-github-right-for-me.md) |
| [Git](https://git-scm.com/downloads) | Copies the repository to your computer | On Windows this also installs **Git Bash**, which the helper scripts need |
| [Godot 4.7.2](https://godotengine.org/download/archive/) (the standard version, not .NET) | The editor you make the game in | Use 4.7.x, and 4.7.2 if you can. The build checks the first two numbers: see [Use the same Godot version](docs/guides/team.md#rules-for-everyone) |
| An [itch.io](https://itch.io) account | Where players find the game | Optional. You can release only on GitHub |

You do not need to know how GitHub Actions works. If a word is new, see the
[glossary](docs/reference/glossary.md).

## Quick start

This is the short version. [Start a new game](docs/getting-started/new-game.md) has every detail, and
[Add this to a game you already have](docs/getting-started/existing-game.md) covers an existing project.

1. **Make your own copy.** On this repository's page, click **Use this template**, then **Create a new
   repository**. Give it a name in lowercase words joined with `-`, such as `my-first-game`.
2. **(Optional) Create the itch.io page.** On itch.io choose **Create new project**. Use the same name in the page
   address, set **Kind of project** to **HTML**, and save it as a draft. Then create an API key under
   **Settings → API keys**.
3. **Copy it to your computer** and fill in your names. In a terminal (on Windows, open **Git Bash**):

   ```bash
   git clone https://github.com/YOUR-NAME/my-first-game.git
   cd my-first-game
   bash tools/local-project-setup/run.sh
   ```

   The script asks four questions and changes the project to match your answers. If it does not work, the
   [manual steps](docs/getting-started/new-game.md#no-bash-change-the-files-by-hand) show the few edits to make by
   hand.
4. **Open the game in Godot.** Start Godot 4.7.2, click **Import**, choose `project/project.godot`, and press
   **F5**. An empty window opens. That is your game, ready to fill.
5. **Set up the repository on GitHub.** Run `bash tools/github-repo-setup/setup.sh` (it needs the
   [GitHub CLI](https://cli.github.com)). It sets the merge rules and a `release` environment, and stores your itch.io
   key. To do it by hand, see [Start a new game](docs/getting-started/new-game.md#4-set-up-the-repository). The
   squash-merge setting matters, because GitHub reads the release size from the merge message.
6. **Try it safely.** The script from step 3 printed a command that saves your changes on a new branch. Run it,
   then on GitHub click **Compare & pull request** and **Create pull request**. Open the **Actions** tab. After a few
   minutes you should see a green tick. Nothing is published yet.

   <details>
   <summary>Show what the Actions tab looks like</summary>

   <img src="docs/images/actions-run-list.png" width="420" alt="The Actions tab: a list of runs, each with a green tick, a red cross or a grey skipped icon">
   </details>
7. **Release.** Click **Squash and merge**. A second build runs and creates release `v0.0.1`. Look at the
   **Releases** page. If you set up itch.io, open the project, go to **Edit game → Uploads**, and tick **This file
   will be played in the browser** for the `html` upload. When you are happy with the page, set its **Visibility**
   to **Public**.

From now on, follow this routine: make a branch, change the game, open a pull request (a **draft** one while you
are still working), wait for the green tick, and merge. Each merge is a new release.

## Choosing how big a release is

A merge makes a **patch** release (`v1.2.3` becomes `v1.2.4`) unless the pull request title or description says
otherwise:

| Add this to the title or description | Result          | Use it for                         |
| ------------------------------------ | --------------- | ---------------------------------- |
| `[increment:major]`                  | `1.2.3 → 2.0.0` | Big or breaking changes            |
| `[increment:minor]`                  | `1.2.3 → 1.3.0` | New features                       |
| nothing (or `[increment:patch]`)     | `1.2.3 → 1.2.4` | Fixes and small changes            |
| `[increment:none]`                   | No release      | Notes, documentation, art files    |

For example, give a pull request the title `Add double jump [increment:minor]`. To release only when you decide,
see [Versions and releases](docs/guides/releases.md#versions-and-releases).

## Where are my builds?

- **GitHub Releases:** the **Releases** section on the right side of the repository's front page, with a
  download for each platform.
- **itch.io:** the page you made in step 2, after a release.
- **Every pull request:** open the build on the **Actions** tab and scroll down to **Artifacts**. Download
  `exports` to try a change before you merge it. GitHub keeps artifacts for 14 days by default.

Windows and macOS may warn players that the game comes from an unknown publisher, because the builds are not
signed. That is normal for a small game. The [risks page](docs/guides/risks.md) explains it.

## When something goes red

A red cross on the **Actions** tab means a step failed. Click the run, click the red job, and open the step with the
red cross. The message there says what is wrong, and the
[troubleshooting table](docs/guides/troubleshooting.md) covers most messages. The usual causes in the first run are
a wrong project name, a missing itch.io key, an itch.io page that does not exist yet, or an itch.io account that has
not confirmed its email address.

<details>
<summary>Show a failed run</summary>

<img src="docs/images/run-failed.png" width="420" alt="A failed run: the Export job has a red cross, and the jobs after it are skipped">
</details>

## Documentation

All pages are listed in the [documentation index](docs/README.md). The ones you will need first:

- [Start a new game](docs/getting-started/new-game.md) and
  [add this to a game you already have](docs/getting-started/existing-game.md)
- [Working in a team](docs/guides/team.md)
- [FAQ](docs/reference/faq.md), [Troubleshooting](docs/guides/troubleshooting.md) and
  [Glossary](docs/reference/glossary.md)
- [Is GitHub right for me?](docs/getting-started/is-github-right-for-me.md): GitHub compared with GitLab, Forgejo and
  Codeberg
- [Architecture overview](ARCHITECTURE.md): where each part lives, for people who change the template

To test your exports on your own computer before you push, run `bash tools/local-export/run.sh` (it needs
[podman](https://podman.io) or [Docker](https://www.docker.com)).

## What is in the repository

- `project`: your game. It starts as an empty 2D scene, `project/src/game.tscn`.
- `.github`: the build instructions for GitHub (`workflows/ci.yml`), the optional label, Steam and GOG files, and the
  issue and pull request templates.
- `gog`: starting points for the GOG project files. Used only if you switch on the GOG upload.
- `artwork`: [Inkscape templates](artwork/README.md) for the itch.io, Steam and GitHub images.
- `docs`: the guides, in folders by purpose, starting at the [index](docs/README.md).
- `tools`: [helper scripts](tools/README.md) for setup, local exports, the Android key and code formatting.
- `exports`: where builds are written. Git ignores what is inside.

## Credits and license

This template started as a port of [James Pryor's GitLab Godot template](https://gitlab.com/geekwagon/shared/godot-template).
It is licensed under the MIT License: see [LICENSE](LICENSE).
