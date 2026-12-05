# Using another host

If you decide GitHub is not the right home, this page says what to do with this template: how much of it
carries over, which ready-made templates exist for GitLab, Forgejo and Codeberg, and how to move later.
The comparison itself is in [Is GitHub right for me?](is-github-right-for-me.md).

Back to the [docs index](../README.md).

## Using the template elsewhere

A ready-made template may save you the port: see [Ready-made templates](#ready-made-templates-for-the-other-hosts) below.

### GitLab

The workflow uses GitHub Actions, so it does not run on GitLab. You would write a `.gitlab-ci.yml`
with the same stages (version, export, release, upload). The build image, the export steps and the
scripts carry over. This template started from the GitLab template
[geekwagon/godot-template](https://gitlab.com/geekwagon/shared/godot-template). The
[original `godot-ci` project](https://github.com/abarichello/godot-ci) has example files for both
GitLab CI and GitHub Actions.

### Forgejo and Codeberg

Forgejo Actions understands workflow files like the ones GitHub uses, and the Forgejo documentation
describes how they differ. Going by its reference page, these parts of this template need work:

- the `environment:` key and the protected secrets that go with it (the reference does not list it),
- the job-level `permissions:` blocks and the `merge_group` trigger (not listed either),
- the release job, which uses the GitHub CLI (`gh`) and so needs the Forgejo API instead,
- the artifact upload and download actions, whose versions must match what your Forgejo runner
  supports,
- the job labels (`runs-on`), which name your own runner, and the runner itself, which you provide.

This is a porting project of a day or so, not a setting.

## Ready-made templates for the other hosts

If you choose another host, start from a template that already targets it instead of porting this one.
Activity and licence were read from each host's API on 2026-12-05. Check them again, and look at the
Godot version a template pins before you use it.

| Host | Template | What it gives you | Watch out for |
| ---- | -------- | ----------------- | ------------- |
| GitLab | [geekwagon/shared/godot-template](https://gitlab.com/geekwagon/shared/godot-template) | The closest match to this template, and where this one came from. GitLab CI, exports for web, Linux, Windows, macOS and Android, version tags from commit markers, GitLab releases, itch.io upload, setup scripts. MIT. Recently active. | It builds its own container image into a GitLab registry, which is more to set up than using a public image. |
| GitLab | [abarichello/godot-ci](https://github.com/abarichello/godot-ci) | The public build image used here, plus a `.gitlab-ci.yml` with exports, itch.io upload, GitLab Pages and Android signing. MIT, actively maintained. | A set of example jobs, not a project template. No versioning or release logic. |
| GitLab | [sdggames/template](https://gitlab.com/sdggames/template) | An empty Godot 4 project with GdUnit4 unit tests, a logger and an in-game console, built and deployed to itch.io by GitLab CI. | It pins Godot 4.2.2, uses git submodules and its own Docker images. Read it for the test setup, do not copy it as it is. |
| Forgejo, Gitea | [`gitea-godot-ci.yml` in abarichello/godot-ci](https://github.com/abarichello/godot-ci/blob/master/gitea-godot-ci.yml) | A Gitea Actions workflow for Windows, Linux, web and macOS exports with the same public image. Forgejo started as a fork of Gitea, and its Actions follow the same model. | It pins Godot 4.5.0 and a Gitea-specific artifact action. Expect to update both, and to name your own runner. |
| Codeberg, Forgejo | [Tracteur/tracteur-godot-jamlate](https://codeberg.org/Tracteur/tracteur-godot-jamlate) | A template repository with a Forgejo Actions workflow that builds a small web 3D game with Nix and publishes it to a branch. Godot 4.3. | Built for game jams and web size, not for releases to itch.io. Its workflow asks for a runner labelled `16gb-4core`, which you would have to provide. |
| Codeberg | [Taffer/hello-godot-ci](https://worktree.ca/taffer/hello-godot-ci) | A Woodpecker CI pipeline that builds Linux, macOS and Windows when you push a tag, then creates a release with the files. Godot 4.4 image. | The project moved off Codeberg to the address in the link and is archived, so read-only. Good to learn from. |
| Forgejo (Woodpecker) | [OrvilleQ/Godot-CI](https://github.com/OrvilleQ/Godot-CI) | A Woodpecker plugin for Godot on Gitea or Forgejo. | Last updated in April 2024. Use it only as a reference. |

What this means in practice:

- **GitLab has a good option.** The geekwagon template is the one this repository was ported from, so it has the
  same features, and its GitLab-specific notes apply.
- **Forgejo and Codeberg have no template that combines versioning, releases and itch.io upload.** The best
  start is the Gitea workflow from `godot-ci` for the exports. Then add release and upload steps yourself. Plan
  on running your own runner. If you want a Forgejo version of this template, treat it as a separate
  project.
- **For tests**, look at the GdUnit4 setup in the sdggames template. This template has optional test recipes: see [Checks and tests](../extras/checks-and-tests.md).

## Moving later

- **Git history** moves between hosts without loss. Tags and branches come with it.
- **Issues and pull requests** can be imported by most hosts, with some loss of detail. Check the
  target's importer first.
- **CI files** do not move. Expect to rewrite them, which is the largest cost of switching.
- Keep the build **steps in scripts** that any host can run. The scripts in `tools/` and the steps in
  `.github/actions/godot-prepare` are written that way as far as possible.
- itch.io and the build image do not care where the code lives.
