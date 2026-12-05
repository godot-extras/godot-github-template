# GitHub settings

The settings you must change on github.com.

Back to the [docs index](../README.md).

The script `tools/github-repo-setup/setup.sh` sets the first rows for you (pull request merging,
branch deletion, workflow permissions, the environment and its secrets, `AUTO_PUBLISH`, GitHub Pages and the code owners
file). The other settings need the website. Paths are under **Settings** unless noted.

| Setting | Where | Value | Why |
| ------- | ----- | ----- | --- |
| Actions enabled | Actions → General | Allow actions (at least `actions/*` and GitHub-created actions) | Organisations may restrict this. The workflow uses `actions/checkout`, `upload-artifact`, `download-artifact` and `actions/labeler`. |
| Workflow permissions | Actions → General | Read repository contents | The workflow asks for more only in the release job. Leave **Allow GitHub Actions to create and approve pull requests** off. |
| Fork pull request workflows | Actions → General | Require approval for all external contributors | Stops strangers running workflows on your minutes. Fork runs never get secrets. |
| Merge buttons | General → Pull Requests | Allow squash merging only; default message: pull request title and description | The release markers are read from the commit messages on `main`. |
| Auto-merge | General → Pull Requests | Off, unless you use a merge queue (then on) | Lets a pull request merge by itself once its checks pass. A merge queue needs it. The setup script asks. |
| Delete branches on merge | General → Pull Requests | On | Housekeeping. |
| Environment `release` | Environments → release | **Deployment branches and tags: only `main`.** Optionally add required reviewers. | The itch.io upload, the Android release build and the GitHub release run in it. With reviewers, all three wait for an approval. |
| Secrets | Environments → release → Environment secrets | `BUTLER_API_KEY`, the three Android secrets if used, the three Steam secrets if used, the GOG secrets if used, and `ANNOUNCE_WEBHOOK_URL` if `ANNOUNCE` is on | Environment secrets can only be read by jobs that run in the environment, so a pull request cannot get them. Repository secrets also work, but any branch in the repository can read them. |
| GitHub Pages | Pages → Build and deployment → Source | **GitHub Actions** (only if `DEPLOY_PAGES` is `true`) | The **GitHub Pages** job publishes the web build. Free for public repositories, a paid plan is needed for private ones. The setup script can turn it on. |
| Variable `AUTO_PUBLISH` | Secrets and variables → Actions → Variables | Unset or `true`: every merge to `main` releases. `false`: merges only build, release by hand. | See [Releasing](team.md#releasing). |
| Rules for `main` | Rules → Rulesets (or Branches) | See [Protecting main](protect-main.md) | So only exported, reviewed code is released. |
| Code owners | `.github/CODEOWNERS` | Owners of `.github/`, `project/export_presets.cfg` and `tools/` | The script can write the file. Needs **Require review from Code Owners** in the rule. |
| Dependabot | Code security (Dependabot is included in every plan; GitHub Code Security and Secret Protection are paid add-ons) | Enable Dependabot alerts and security updates. Version updates come from `dependabot.yml`. | Keeps the actions up to date. |
| Template repository | General | On (template repository only) | Gives the **Use this template** button. |
| Social preview | General | Optional 1280x640 image | See [Image sizes](../extras/itch-io-images.md). |

## Plans and private repositories

What you can use depends on your GitHub plan and on whether the repository is public. The table is from
GitHub's documentation, read on 2026-12-05. Check it again, because plans change.

| Feature | Public repository | Private, GitHub Free | Private, Pro or Team | Private, Enterprise |
| ------- | ----------------- | -------------------- | -------------------- | ------------------- |
| Branch rules, rulesets, required reviews, code owners | Yes | No | Yes | Yes |
| Environments, environment secrets, deployment branches | Yes | No | Yes | Yes |
| Merge queue | Yes, if the owner is an organisation | No | No | Yes, on Enterprise Cloud |
| Required reviewers on an environment | Yes | No | No | Yes |

What this means for the template:

- **Public repository:** everything in this guide works, on any plan.
- **Private repository on Free:** GitHub's documentation says environments are not available, and that branch
  protection, rulesets and required reviewers need a paid plan. Plans and rules change, and an organisation can be
  treated differently, so check your own plan. If `setup.sh` cannot create the environment on your
  plan, it falls back to repository secrets. In that case, remove the `environment: release` lines from `ci.yml`.
  Any branch of the repository can read repository secrets, so give write access only to people you trust.
- **Private repository on Pro or Team:** branch rules, environments, secrets and deployment branches
  work. Required reviewers on the environment do not. Use `AUTO_PUBLISH=false` and let only a release
  manager run the workflow, see [Releasing](team.md#releasing).
- **Private repository on Enterprise:** all of it works.

See [Is GitHub right for me?](../getting-started/is-github-right-for-me.md) for what the plans cost and how GitLab, Forgejo and
Codeberg compare.
