# Automatic labels

Optional workflows that add labels to issues and pull requests for you. Delete a workflow file to turn its
labels off.

Back to the [docs index](../README.md).

There are two workflows, one for issues and one for pull requests. Neither uses a third-party action. The
file labeler is GitHub's own `actions/labeler`.

**Issues**, in `.github/workflows/label-issues.yml`:

- A bug report gets a label such as `version: v1.2.4`, taken from the **Game version** answer. A build number
  like `v1.2.4.57` is cut back to three parts. An answer that is not a version gets `version: unknown`.
  Editing the answer replaces the label.
- A bug report also gets `platform: web`, `platform: windows` and so on, taken from the **Where do you play?**
  answer.
- If the reported version is older than the latest release, the issue gets `outdated-version`, and the
  workflow posts one polite comment asking the reporter to try the latest release. Editing the answer to a
  current version removes the label.
- Every new issue gets `needs-triage`. The label is removed when someone other than the author adds a label
  or an assignee. The labels that the form adds itself do not count.

A bug report after the workflow ran. It was created from the command line with the same answers as the form,
so it has no issue type:

<details>
<summary>Show a labelled bug report</summary>

<img src="../images/issue-labels.png" width="420" alt="A bug report with the labels bug, needs-triage, outdated-version, platform: windows and version: v0.0.1, and a comment from the bot">
</details>

An issue form cannot do this by itself, because it cannot build a label from what the user types. The
workflow reads the issue text only from the environment, never inside a script. It does not label issues that
were opened before it existed. The labels are created on first use.

**Pull requests**, in `.github/workflows/label-pull-requests.yml` and `.github/labeler.yml`:

- `docs`, `workflow`, `project` or `tools`, based on the files the pull request changes. Edit `labeler.yml` to
  match your folders.
- `release: minor`, `release: major` or `release: none`, based on the `[increment:...]` marker in the title or
  description. The label shows the release size before you merge, see [Releases](../guides/releases.md#versions-and-releases).
<details>
<summary>Show a labelled pull request</summary>

<img src="../images/pull-request-labels.png" width="420" alt="A pull request titled with [increment:minor], with the labels project and release: minor">
</details>

- Only pull requests from branches in the same repository are labelled. A pull request from a fork has a
  read-only token. Labelling forks needs `pull_request_target`, which runs with write access and is easy to
  use unsafely, so the template does not use it.
