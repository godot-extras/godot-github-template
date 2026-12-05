# Protecting main

Rules that stop a bad change reaching `main`, and the optional merge queue. A team needs them, because
a merge to `main` can publish a release. For one person, most are optional.

Back to the [docs index](../README.md). For the rest of working with other people, see [Working in a team](team.md).

## Rules for main

Create a rule for `main` (**Settings → Rules → Rulesets → New branch ruleset**, or **Branches**).
GitHub's documentation lists
[all the available rules](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets).
A good start for a team:

- Require a pull request before merging, with **1 approval**
- Require review from **Code Owners**, and write a `CODEOWNERS` file (the setup script can)
- Require status checks to pass: **Export**. If you switch on `RUN_TESTS`, add **Tests** too. A failing test
  skips Export, and GitHub counts a skipped check as passed, so a required **Export** alone would not stop the merge.
- Block force pushes, and restrict deletion of `main`
- Require conversation resolution before merging
- Optional: **Require branches to be up to date**. This is safer, but everybody must update their
  branch after each merge. A merge queue does this for you, and the workflow already listens for it, see [Using a merge queue](#using-a-merge-queue).

Notes:

- The **Export** check appears in the list only after the workflow has run once.
- Draft pull requests skip the workflow. GitHub counts a skipped check as passed, but nobody can merge a draft
  anyway, and the workflow runs when you mark the draft ready.
- The release job creates the tag through the release API and never pushes commits, so a
  rule that requires pull requests does not block it.
- If you add a **tag** ruleset (for example to protect `v*`), allow the GitHub Actions
  app to create tags. Otherwise the release job fails with a permission error.
- Rulesets and branch protection on **private** repositories need GitHub Pro or Team, see
  [Plans and private repositories](settings.md#plans-and-private-repositories). Without
  them, nothing stops a direct push to `main`, and so nothing stops an accidental release. In that
  case, set `AUTO_PUBLISH` to `false`.

## Using a merge queue

A merge queue builds each pull request on top of the latest `main` before merging it. Two pull requests that
pass alone therefore cannot break `main` together. The workflow already has the `merge_group` trigger it needs.

Merge queues are available according to GitHub's
documentation for public repositories owned by an organisation, and for private ones
on Enterprise Cloud. A repository on a personal account does not have them. To set one up:

1. A **branch ruleset** (Settings → Rules → Rulesets) for the default branch with **Require merge queue**, merge
   method **Squash**, and **Require status checks to pass** with `Export` as the required check (and `Tests` if `RUN_TESTS` is on). Rulesets on
   private repositories need a paid plan, see [Plans and private repositories](settings.md#plans-and-private-repositories).
2. **Allow auto-merge** switched on (Settings → General → Pull Requests). Without it, `gh pr merge` fails with
   `Auto merge is not allowed for this repository`, even though the merge queue is on. The setup script asks
   whether to switch it on. Answer yes.
3. Merge by clicking the merge button on the pull request, or run `gh pr merge`. The pull request goes into the
   queue (state `AWAITING_CHECKS`) instead of merging at once.

For a pull request titled `... [increment:minor]`, this happens:

- The queue runs the workflow on a `gh-readonly-queue/main/...` branch. **Version** and **Export** run, and nothing
  is published or uploaded.
- After the merge, the normal push to `main` runs and publishes **v0.1.0**. The squashed commit message keeps the
  marker from the title, so the release size is right.
- The build runs three times for one change: on the pull request, in the queue, and after the merge.
