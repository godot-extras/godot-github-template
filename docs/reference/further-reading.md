# Further reading

Official documentation for the things this template uses.

Back to the [docs index](../README.md).

**GitHub: workflows and security**

- [GitHub Actions documentation](https://docs.github.com/en/actions) and the
  [workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)
- [Events that trigger workflows](https://docs.github.com/en/actions/using-workflows/events-that-trigger-workflows)
  (pull requests, pushes, manual runs, merge queue)
- [Manually running a workflow](https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-workflow-runs/manually-running-a-workflow),
  [skipping workflow runs](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/skip-workflow-runs) and
  [re-running workflows](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/re-run-workflows-and-jobs)
- [Variables](https://docs.github.com/en/actions/learn-github-actions/variables) and
  [Using secrets](https://docs.github.com/en/actions/security-guides/using-secrets-in-github-actions)
- [Managing environments for deployment](https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-deployments/managing-environments-for-deployment)
  (required reviewers, deployment branches, environment secrets)
- [Security hardening for GitHub Actions](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions)
  and [the automatic token](https://docs.github.com/en/actions/security-guides/automatic-token-authentication)
- [Concurrency](https://docs.github.com/en/actions/writing-workflows/choosing-what-your-workflow-does/using-concurrency)
  and [creating a composite action](https://docs.github.com/en/actions/sharing-automations/creating-actions/creating-a-composite-action)
- [Keeping actions up to date with Dependabot](https://docs.github.com/en/code-security/dependabot/working-with-dependabot/keeping-your-actions-up-to-date-with-dependabot)
- [GitHub Pages with a custom workflow](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)
- [Budgets and alerts](https://docs.github.com/en/billing/concepts/budgets-and-alerts)
- [GitHub CLI manual](https://cli.github.com/manual/)

**GitHub: repositories, pull requests and issues**

- [Creating a repository from a template](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-repository-from-a-template)
  and [creating a template repository](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-template-repository)
- [About rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets),
  [code owners](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners)
  and [merge queues](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue)
- [Squash merging](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/configuring-commit-squashing-for-pull-requests),
  [draft pull requests](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/changing-the-stage-of-a-pull-request)
  and [automatically generated release notes](https://docs.github.com/en/repositories/releasing-projects-on-github/automatically-generated-release-notes)
- [Issue forms](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/syntax-for-issue-forms),
  [security policies](https://docs.github.com/en/code-security/getting-started/adding-a-security-policy-to-your-repository) and
  [contributor guidelines](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/setting-guidelines-for-repository-contributors)
- [Git LFS on GitHub](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-git-large-file-storage)
  and [about large files on GitHub](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github),
  with the [`git lfs migrate` manual](https://github.com/git-lfs/git-lfs/blob/main/docs/man/git-lfs-migrate.adoc)

**Godot**

- [Exporting projects](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html)
  and the [command line tutorial](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html)
  (`--headless`, `--export-release`)
- Platform guides: [web](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html),
  [Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) and
  [macOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html)
- [Version control systems](https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html)
- [GDScript style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html)
- [Release policy](https://docs.godotengine.org/en/stable/about/release_policy.html) and the
  [download archive](https://godotengine.org/download/archive/), for choosing and finding versions

**Code checks and tests**

- [GDScript Toolkit](https://github.com/Scony/godot-gdscript-toolkit), the `gdformat` formatter and `gdlint` linter
- [Godot Doctor](https://github.com/codevogel/godot_doctor), a scene and resource checker you can run in CI
- [GdUnit4 command line](https://godot-gdunit-labs.github.io/gdUnit4/latest/advanced_testing/cmd/) and
  [GUT command line](https://gut.readthedocs.io/en/latest/Command-Line.html)

**Stores**

- [Butler](https://itch.io/docs/butler/), [pushing builds](https://itch.io/docs/butler/pushing.html) and
  [HTML5 games on itch.io](https://itch.io/docs/creators/html5)
- [Uploading to Steam](https://partner.steamgames.com/doc/sdk/uploading),
  [SteamCMD](https://developer.valvesoftware.com/wiki/SteamCMD) and [GodotSteam](https://godotsteam.com/)
- [Gradle builds for Android](https://docs.godotengine.org/en/stable/tutorials/export/android_gradle_build.html),
  [Google Play Console](https://play.google.com/console/about/) and
  [Android App Bundles](https://developer.android.com/guide/app-bundle)

**Other hosts**

- GitLab: [CI/CD documentation](https://docs.gitlab.com/ci/) and [runners](https://docs.gitlab.com/ci/runners/)
- Forgejo: [Actions for users](https://forgejo.org/docs/latest/user/actions/) and
  [for administrators](https://forgejo.org/docs/latest/admin/actions/)
- Codeberg: [CI documentation](https://docs.codeberg.org/ci/) and the
  [FAQ](https://docs.codeberg.org/getting-started/faq/)
- [Woodpecker CI](https://woodpecker-ci.org/docs/intro)
- Comparison and ready-made templates: [Is GitHub right for me?](../getting-started/is-github-right-for-me.md) and
  [Using another host](../getting-started/other-hosts.md)

**Tools used here**

- [`barichello/godot-ci`](https://github.com/abarichello/godot-ci) on
  [Docker Hub](https://hub.docker.com/r/barichello/godot-ci)
- [actionlint](https://github.com/rhysd/actionlint) and [ShellCheck](https://www.shellcheck.net/)
- [Git LFS](https://git-lfs.com/) and [Semantic Versioning](https://semver.org/)
