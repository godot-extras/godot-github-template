# Working in a team

For a game made by several people. If you work alone, most of it is optional, but [Protecting main](protect-main.md) and [Secrets and ownership](#secrets-and-ownership) still help.

Back to the [docs index](../README.md).

## Agree on roles

| Role | Does | Needs |
| ---- | ---- | ----- |
| Admin | Repository settings, rules, environment, secrets | Admin access. Keep this to one or two people. |
| Release manager | Presses **Run workflow** to release, or approves a release | Write access. Listed as a reviewer of the `release` environment where your plan allows it. |
| Everyone else | Branches and pull requests | Write access. They cannot read the release secrets. |

## Rules for everyone

1. **Use the same Godot version.** Write it in your README, for example "Godot 4.7.x". The build
   fails with a clear message when someone saves the project with another minor version, because
   Godot changes `config/features` and may rewrite files. Do not accept a Godot upgrade in
   passing. Upgrade in its own pull request, see
   [Updating Godot](releases.md#updating-godot-or-the-build-image).
2. **Commit what Godot needs, and nothing else.** Commit `project.godot`, `export_presets.cfg`,
   scenes, scripts, and the `.import` and `.uid` files next to your assets. Do not commit `.godot/`,
   the `exports` folder, keystores or `.env` files. The template's `.gitignore` files cover these.
3. **One change per branch, one pull request per change.** Keep pull requests small. Open a **draft**
   pull request while the work is unfinished. The workflow skips drafts, which saves minutes, and runs when you
   click **Ready for review**. See [Opening pull requests as drafts](#opening-pull-requests-as-drafts). Draft pull requests are not available in private repositories on GitHub Free.
4. **Write the pull request title as a release note.** The generated release notes list the pull
   request titles. If the change needs it, add `[increment:minor]` or `[increment:major]` to the title or description,
   see [Versions and releases](releases.md#versions-and-releases).
5. **Merge only when the `Export` check is green**, and use squash merge.
6. **Do not change `export_presets.cfg` or the workflow casually.** A wrong preset breaks
   everybody's builds. Put these files under code owners, see [Protecting main](protect-main.md).
7. **Merge Dependabot pull requests** when their builds are green. Dependabot is a GitHub helper that
   proposes updates to the actions the workflow uses, in one pull request a month. These updates do not touch your game.
8. **Test exports before opening the pull request** when you change presets, plugins or
   export-related settings: `bash tools/local-export/run.sh`.

## Avoid Godot merge conflicts

- Scenes (`.tscn`) and resources (`.tres`) are text, but two people editing the **same scene** at
  the same time will conflict. Split large scenes into smaller ones, and agree who edits which
  scene.
- Pull `main` into your branch often. Resolve conflicts by opening the project in Godot
  afterwards, not by choosing one side blindly. Pay extra attention to `project.godot` (input map,
  autoloads) and `export_presets.cfg`.
- Git cannot merge binary assets (images, audio, models). For large or frequently changing
  ones, use [Git LFS](https://git-lfs.com/). The template's `.gitattributes` has a commented block you
  can enable, see [Large files and Git LFS](../extras/large-files.md). Every team member must install Git LFS (`git lfs install`) **before** they clone.
  Git LFS can also [lock a file](https://github.com/git-lfs/git-lfs/blob/main/docs/man/git-lfs-lock.adoc)
  so nobody else edits it at the same time.
- Git LFS has storage and bandwidth limits, and every workflow run that checks out the project
  downloads the LFS files. See [Caveats and risks](risks.md).
- The Godot team gives version control tips in
  [Version control systems](https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html).

## Releasing

There are two ways to run releases. Choose one and tell the team.

- **Every merge releases (the default).** This is simple, and the version always matches `main`. The
  downside is that every merged pull request becomes a public itch.io update. It suits a small
  team that merges only finished work.
- **Releases on request.** Set the repository variable `AUTO_PUBLISH` to `false`. Merges to `main`
  build only. To release, open **Actions → CI → Run workflow**, choose `main`, tick **Publish**
  and run. The release manager does this when the game is ready. Markers such as
  `[increment:minor]` in any commit since the last release still count.

With either way, you can also add **required reviewers** to the `release` environment (on a private repository this needs GitHub Enterprise, see [Plans and private repositories](settings.md#plans-and-private-repositories)). Then every
release waits until a reviewer approves it, and the builds are ready by then.

A release in a team, with the optional approval step:

```mermaid
sequenceDiagram
    participant Dev as Teammate
    participant GH as GitHub
    participant CI as Workflow
    participant RM as Release manager
    participant Itch as itch.io
    Dev->>GH: Open a pull request
    GH->>CI: Build all platforms (no secrets)
    CI-->>GH: Green check
    Dev->>GH: Review, then squash merge to main
    GH->>CI: Run on main
    CI->>CI: Version and export
    Note over CI,RM: Optional approval step
    CI->>RM: Waiting for approval
    RM->>CI: Approve
    CI->>Itch: Upload builds (BUTLER_API_KEY)
    CI->>GH: Create tag and release with downloads
```

Other things that come up:

- **A bad release.** Revert the pull request, merge the revert and release again. Never delete a
  tag to "undo" a release that people already downloaded. The new release replaces the old one on
  itch.io.
- **A hotfix.** This is an ordinary pull request. Keep it small, merge it and release.
- **A release you do not want to publish yet.** Add `[increment:none]` to the commit, or switch
  `AUTO_PUBLISH` off first.
- **Several people merge at once.** Runs on `main` queue. If more than one is waiting, GitHub keeps
  the newest, and its release includes the skipped commits.

## Secrets and ownership

Secrets are tied to people, and a team can lose access when a person leaves.

- **The itch.io API key** belongs to one itch.io account, and that account must be allowed to
  upload to the project. Prefer a studio account, or write down whose key it is. When that person
  leaves, make a new key and update `BUTLER_API_KEY`.
- **The Android keystore** cannot be replaced once you have published an app with it. Store the
  file and its password in a password manager the team shares, plus an offline backup. Make
  sure at least two people know where they are.
- **Environment secrets**: repository admins can update them, but nobody can read them back.
  Keep the originals somewhere safe.
- **Rotate** the key and the keystore password if you think someone who had them is no longer
  trusted. Revoke an itch.io key on itch.io.
- Do not paste secrets into issues, pull requests, chat or workflow files.

## What the workflow checks for you

- Every platform exports, and the expected files exist
- The Godot version of the project matches the build image
- `config/version` exists, and the workflow writes the version into the build
- The workflow never publishes a release from a pull request, a draft or a fork, or while a placeholder is still in `ci.yml`
- Re-running an old run cannot publish old builds over a newer release
- Only releases on `main` can read secrets

## What it does not check

- That the game works. The template runs no tests by default. Add one of the [optional checks and
  tests](../extras/checks-and-tests.md) and make it a required check.
- That a build is valid on a real device or in a browser. Play each release once.
- That your code style is consistent, unless you switch on the optional
  [GDScript format check](../extras/checks-and-tests.md#check-gdscript-formatting). See also the
  [GDScript style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html).

## Onboarding a new team member

1. Add them to the repository with **Write** access (not Admin).
2. They install the Godot version named in your README, Git, and Git LFS if you use it.
3. They clone the repository, open `project/` in Godot and let it import.
4. They read this page and make a first small pull request to see the workflow run.

## Opening pull requests as drafts

GitHub has no setting that makes new pull requests drafts, and a workflow cannot do it either: GitHub refuses
the token that workflows get when it tries to convert a pull request to a draft (`Resource not accessible by
integration`). A workflow would need a personal access token or a GitHub App, which this
template does not ask for. So it stays a habit:

- On github.com, click the arrow next to **Create pull request** and choose **Create draft pull request**.
- On the command line, run `gh pr create --draft`.
- Click **Ready for review** when the work is done. The build runs at that point.

A pull request opened without the draft step builds straight away. That costs minutes but is not wrong.

GitHub offers draft pull requests in public repositories on every plan, but in private repositories only on GitHub
Team and Enterprise. On GitHub Free with a private repository, push your branch and open the pull request when the
work is ready.
