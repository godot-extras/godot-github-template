# For people who maintain the template

Most users can skip this page. It is for whoever changes the workflow, the scripts or this template itself.

Back to the [docs index](../README.md). For a map of the files and jobs, read the [architecture overview](../../ARCHITECTURE.md) first.

## Changing the workflow

Check workflow and script changes before you push. Use containers, so you do not need to install anything:

```bash
podman run --rm -v "$PWD:/repo" -w /repo docker.io/rhysd/actionlint:latest .github/workflows/ci.yml
podman run --rm -v "$PWD:/mnt" -w /mnt docker.io/koalaman/shellcheck:stable -x tools/*/*.sh
```

These commands catch syntax and shell mistakes, not wrong settings. Only a run on GitHub shows wrong settings.
In PowerShell, write `${PWD}` instead of `$PWD`, and list the script files instead of `tools/*/*.sh`.
`actionlint` does not check the scripts in `.github/actions/godot-prepare/action.yml`.

## Editing the docs

- Every page opens with a title, a one-line purpose and a link back to the index. When you add a page, update
  the index in [docs/README.md](../README.md).
- Pages are in folders by purpose: `getting-started` (choosing and starting), `guides` (using it every day),
  `extras` (optional features and recipes), `reference` (FAQ, glossary, further reading) and `about` (the template
  itself). The folders match the groups in the index. Put a new page in the folder that fits. When you move
  a page, fix every link and every `docs/...` path in the scripts and workflows, then run the link check.
- The diagrams in these docs and the README are [Mermaid](https://mermaid.js.org/), which GitHub draws
  itself. Each diagram sets its own colours, so it reads well on both the light and the dark GitHub theme.
  Edit the text of the diagram, and check it in GitHub's preview.
- Plans, prices and limits on [Is GitHub right for me?](../getting-started/is-github-right-for-me.md) and in
  [Plans and private repositories](../guides/settings.md#plans-and-private-repositories) come from the providers' pages
  and were last read on 2026-12-05. Check them again before you rely on them.

## Screenshots

The pictures in `docs/images/` were taken logged out, with the account name replaced by `your-name`.
They show the GitHub page layout of that day, so they may need retaking when GitHub changes. Pages that need
a login (settings, environments, rulesets, the new-issue form) have no screenshots. Crop away the GitHub
header and footer, and keep each image about 1000 pixels wide.

## Where to find things

- [Design decisions](design-decisions.md): why the template is built this way, and what each choice costs.
- [Template changelog](template-changelog.md): what changed and when.
