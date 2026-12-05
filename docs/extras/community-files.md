# Files for a public or open-source game

If other people play your game, report bugs, or send changes, a few extra files help. The template includes
issue forms. This page gives ready-to-use text for the other files, so you can copy what you need.

Back to the [docs index](../README.md).

## Issue forms (already included)

`.github/ISSUE_TEMPLATE/` holds a bug report form and a feature request form. They ask for the game version
and platform, which you need to reproduce a problem. Edit the wording, the labels and the platform
list to match your game. See GitHub's
[issue form syntax](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/syntax-for-issue-forms).

The forms also set the **Issue type** to `Bug` and `Feature` (the `type:` line at the top of each form). These
are the names of GitHub's default issue types. If your repository or organisation uses other type names, change
the line, or remove it to leave the type empty. The forms use the labels `bug` and `enhancement`, which new
repositories have by default.
They work together with the [automatic labels](automatic-labels.md).

## CONTRIBUTING.md

Create a `CONTRIBUTING.md` in the repository root. GitHub then shows it to people who open an issue or a
pull request, see
[setting guidelines for contributors](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/setting-guidelines-for-repository-contributors).
Here is a starting text to edit:

```markdown
# Contributing

Thank you for wanting to help. Here is how changes work in this project.

## Before you start

- For a big change, open an issue first so we can agree on it.
- Use Godot 4.7.x, the standard version (not .NET). The build fails with another version.

## Making a change

1. Fork the repository, or make a branch if you have write access.
2. Make one change per pull request, and keep it small.
3. Open a draft pull request while you work (the arrow on the green button, then **Create draft pull request**).
   Click **Ready for review** when it is done.
4. Write the pull request title like a release note, for example "Add a double jump".
5. Wait for the checks to turn green. They build the game for every platform.

## What we look for

- The game still runs and exports.
- Files are saved by Godot as it is, with no unrelated changes.
- Large files follow the rules in `docs/extras/large-files.md`.

By sending a change you agree that it can be used under this project's licence.
```

Change the Godot version, and remove the lines that do not apply. If the game is not open source, say who
may send changes.

## SECURITY.md

A game rarely has a classic security hole, but players do report problems in saves, online features and
downloads. A `SECURITY.md` in the repository root tells them where to send a report. GitHub can also take
reports privately, see
[privately reporting a vulnerability](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability)
and [adding a security policy](https://docs.github.com/en/code-security/getting-started/adding-a-security-policy-to-your-repository).
Here is a starting text:

```markdown
# Security policy

## Supported versions

We fix security problems in the newest release only.

## Reporting a problem

Please do not open a public issue for a security problem. Use **Report a vulnerability** on the Security
tab of this repository, or write to <your contact address>.

We will answer within a week, and tell you when it is fixed.
```

To switch on private reporting, open **Settings → Code security** and enable **Private vulnerability
reporting**. Use a contact address that you read.

## Code of conduct

For a game with an open community, add a code of conduct. GitHub can add a standard one for you, see
[adding a code of conduct](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/adding-a-code-of-conduct-to-your-project).
You still need someone who will act on reports.

## Where to put them

These files belong in your game's repository root (or in `.github/`). The template does not include them
on purpose: the right text depends on whether your game is open source, who maintains it and how people can
reach you.
