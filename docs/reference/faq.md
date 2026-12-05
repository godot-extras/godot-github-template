# Frequently asked questions

Short answers, with links to the page that explains more.

Back to the [docs index](../README.md).

## Cost and hosting

**Is it free?**
For a public repository, yes: every feature and the build minutes are free. A private repository
works on the free plan with limits (about 2,000 Linux minutes a month, and no branch rules or
required reviews). See [Is GitHub right for me?](../getting-started/is-github-right-for-me.md).

**Do I have to use itch.io?**
No. `DEPLOY_ITCH` is `"false"` by default, so releases go only to GitHub, see [Without itch.io](../getting-started/new-game.md#without-itchio). Steam is optional too, see [Steam](../extras/steam.md).

**Can I use GitLab, Forgejo or Codeberg instead?**
Not with this workflow as it is. [Is GitHub right for me?](../getting-started/is-github-right-for-me.md) compares them and
lists ready-made templates for each.

**Is my game's source code public?**
Only if the repository is public. The built game goes to itch.io and the release page, which are public
only if you make them public.

## Setting up

**Which Godot version do I need?**
Godot 4.7.x, the standard version (not .NET). The build uses 4.7.2. It compares the first
two numbers, so a project saved with 4.8 fails with a clear message. See
[Updating Godot](../guides/releases.md#updating-godot-or-the-build-image).

**Can I use C#?**
Not by default. It needs the `mono-` build image and different template paths. Before you rely on it, check
Godot's .NET documentation for what each platform supports. See
[Add this to a game you already have](../getting-started/existing-game.md#5-match-your-history).

**Can I use the Forward+ renderer?**
On desktop and Android, yes. The web export supports only the Compatibility renderer (WebGL 2), so a
project that uses Forward+ cannot build the `html` preset. See [Web export](../extras/web-export.md).

**How do I change the game's name after the setup script?**
The title is `config/name` in `project/project.godot` and the product name in
`project/export_presets.cfg`. `PROJECT_NAME` in `ci.yml` is different: it names the export files and the
itch.io page address. Change it only together with the itch.io page and the export paths.

**Can one repository hold several games?**
No. The workflow builds the one project in `GODOT_PROJECT_DIR`.

## Builds

**How long does a run take?**
For a small project, a pull request typically takes about 2 to 4 minutes, of which about a minute is pulling the
2.6 GB image. A real game takes longer because of its assets. After your first run, read the duration on the
**Actions** tab and use it to estimate your monthly minutes. See [Caveats and risks](../guides/risks.md).

**How do I see how much build time I have used?**
Open **Settings → Billing** on your account or organisation. You can also set a spending limit or alert, see
[Budgets and alerts](https://docs.github.com/en/billing/concepts/budgets-and-alerts).

**How do I skip a build?**
Put `[skip ci]` in the commit message. Be careful: it skips the **whole** workflow. A push to `main` with
it makes no release, and a pull request whose latest commit has it stays "pending" and cannot be merged if
the `Export` check is required. To build without releasing, use `[increment:none]` instead.
See [GitHub's page on skipping workflow runs](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/skip-workflow-runs).

**How do I run a failed build again?**
Open the run on the **Actions** tab and use **Re-run failed jobs** or **Re-run all jobs**. A re-run uses the
same commit, and you can do it up to 50 times. For how this affects versions, see
[Versions and releases](../guides/releases.md#versions-and-releases).

**Can I try a change before I merge it?**
Yes. Open the pull request's run on the **Actions** tab and download the `exports` artifact at the bottom.

**Why is there no build on my pull request?**
GitHub skips draft pull requests until you click **Ready for review**. Draft pull requests are not available in
private repositories on GitHub Free. A pull request from a fork needs approval first. See [Troubleshooting](../guides/troubleshooting.md).

**Can I build only some platforms?**
Yes. Set `BUILD_WEB`, `BUILD_LINUX`, `BUILD_WINDOWS` or `BUILD_MACOS` to `"false"` in the `env` block of `ci.yml`.
The platform is left out of the builds, the GitHub release and itch.io. At least one must stay `"true"`. See
[Customising](../extras/customizing.md#switch-a-platform-off).

**Do pull requests from other people build?**
Yes, but pull requests from forks wait for a maintainer to approve the run, and they never get the secrets.

## Versions and releases

**Why did I get a patch release when I wanted a minor one?**
The marker was not in the commit message on `main`. See
[Versions and releases](../guides/releases.md#versions-and-releases).

**Can I release only when I decide to?**
Yes. Set the repository variable `AUTO_PUBLISH` to `false` and start releases from the **Actions** tab, see
[Releasing](../guides/team.md#releasing).

**Can I release a fix for an older version?**
No. There is one line of releases, from `main`. Fix forward: make the fix, merge it and release.

**How do I show the version inside the game?**
The build writes it into the project setting `application/config/version`. In GDScript:

```gdscript
var version: String = ProjectSettings.get_setting("application/config/version")
```

It has no leading `v` and ends with the run number, for example `1.2.4.57`. In the editor it is `0.0.0`.

**Can I review a release before it is public?**
Yes. Set `RELEASE_TYPE` to `"draft"`. The release is then visible only to people who can write to the repository,
until you publish it on the **Releases** page. The stores are still uploaded, so switch them off if you want to
hold everything back. See [Release types](../guides/releases.md#release-types).

**Can I edit the release notes?**
Yes, on the release page on GitHub. GitHub generates the first version from the pull request titles, so
write them like release notes.

**Can I roll a release back?**
See [Recovery](../guides/recovery.md).

## Teams

**Can teammates read my secrets?**
No. They live in the `release` environment, which only `main` can use. (On a private repository, what you can
use depends on your plan, see [Plans and private repositories](../guides/settings.md#plans-and-private-repositories).)

**Who can make a release?**
Anyone who can merge to `main`, unless you turn `AUTO_PUBLISH` off or add required reviewers.
See [Working in a team](../guides/team.md).

**What if a teammate saves the project with another Godot version?**
The build fails with a message that names both versions. Open the project with the right version and revert
the `config/features` change.

**Where do I put big art and audio files?**
In the repository with Git LFS, or outside it. See [Large files](../extras/large-files.md).

## Code quality

**Can I run tests, or check my code?**
Yes, with optional jobs: a GDScript format check, Godot Doctor for scenes and GdUnit4 for unit tests
(the `RUN_TESTS` switch). See
[Checks and tests](../extras/checks-and-tests.md).

**Why did labels appear on my issue or pull request?**
Two optional workflows add them. See [Automatic labels](../extras/automatic-labels.md). Delete the workflow files if you
do not want labels.
