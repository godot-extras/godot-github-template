# GOG

Optional. Upload each release to GOG, in addition to GitHub, itch.io and Steam. It is off by default, and the rest
of the template works without it.

Back to the [docs index](../README.md).

> **Check a GOG upload with a test setup first.** GOG's tool is available only to developers whose game GOG has
> accepted, so this template cannot ship a ready-made setup. Read this page and GOG's documentation before you
> switch it on, and expect to adjust the project files.

## What you get

When a release is made (see [Releases](../guides/releases.md)), an **Upload to GOG** job runs after the build. The job:

1. Takes the Windows, Linux and macOS builds from the build job. It unzips the Linux and macOS builds first.
2. Downloads GOG's command-line tool, GOG GALAXY Pipeline Builder, from a private address that you keep.
3. For each platform that has a project file in `gog/`, writes a copy of the file with your client secret and
   the exported build, and runs `build-game` with your GOG account. This uploads the build to GOG.
4. Uses the release version as the build's version, for example `v1.2.4.57`.

Android and the web build are not uploaded, because GOG has no place for them.

## Before you start

GOG chooses which games it sells, and this template does not replace any of that.

- Apply to sell your game on GOG, see [GOG's developer documentation](https://docs.gog.com/). If GOG accepts the
  game, you get an account on the **GOG Developer Portal**.
- The Pipeline Builder is downloaded from the Developer Portal (**GOG GALAXY Components**). If you do not see it
  there, GOG's documentation says to ask your Product Manager for access.
- Write down your game's **base product ID** and **client ID** from the portal.
- Decide which platforms you ship. Read GOG's
  [guidelines for Linux games](https://docs.gog.com/linux-guidelines/) before you upload a Linux build.
- GOG reviews the store page and the builds before the game is public. That happens in the portal, not in this
  workflow.

## Set it up

### 1. Keep a private copy of the Pipeline Builder

The download page needs a Developer Portal login, so a workflow cannot fetch it from GOG. Download the Linux
version, and keep it at an address that only you can use and that works with a plain download, for example a
private file store with a link that expires after a long time. Check GOG's terms before you store a copy.
Do not commit the tool to the repository.

Make a checksum, so that the job can check the file before it runs it:

```bash
sha256sum GOGGalaxyPipelineBuilder
```

### 2. Make the project files

GOG describes each build in a `project.json` file. GOG recommends making the first one with the Build Creator
app, see [GOG's Build Creator guide](https://docs.gog.com/bc-quick-start/). The `gog/` folder has a starting point
for each platform, based on the example in GOG's documentation:

| File | Platform |
| ---- | -------- |
| `gog/windows.json` | Windows |
| `gog/linux.json` | Linux |
| `gog/macos.json` | macOS (GOG calls it `osx`) |

A platform switched off with `BUILD_WINDOWS`, `BUILD_LINUX` or `BUILD_MACOS` has no build, so delete its project
file. If the file exists, the upload stops with an error.

1. Replace every `REPLACE_` value: the product IDs, the client ID, the game name, and the `path` of the program
   that starts the game, relative to the build. Look inside a build to find the file names. They are named after
   `PROJECT_NAME`.
2. Leave `clientSecret` empty. The job adds the secret, so it is never committed.
3. Leave the depot `folder` as it is. The job points every depot at the exported build, so use one depot for each
   platform.
4. Delete the files for platforms you do not ship. The job uploads only the platforms that have a file.
5. Compare the files with what the Build Creator makes for your game, and copy over anything your game needs, such
   as dependencies, languages or save game settings.

### 3. Add the secrets

Add these secrets to the `release` environment (see [Settings](../guides/settings.md)):

| Secret | Value |
| ------ | ----- |
| `GOG_USERNAME` | The GOG account name used for uploads |
| `GOG_PASSWORD` | The password of that account |
| `GOG_CLIENT_SECRET` | The client secret from the Developer Portal |
| `GOG_PIPELINE_BUILDER_URL` | The private address of the Pipeline Builder from step 1 |
| `GOG_PIPELINE_BUILDER_SHA256` | Optional. The checksum from step 1. The job stops if the download does not match. |

With the GitHub CLI, for example: `gh secret set GOG_USERNAME --env release`.

### 4. Fill in the values in `ci.yml`

In the `env` block at the top of `.github/workflows/ci.yml`:

| Value | Set it to |
| ----- | --------- |
| `DEPLOY_GOG` | `"true"` |
| `GOG_PROJECT_DIR` | The folder with the project files. The default is `gog`. |
| `GOG_BRANCH` | Empty to use GOG's default, or the name of a branch you made in the Developer Portal |

While `DEPLOY_GOG` is `true` and the project files are missing or still have `REPLACE_` values, nothing is
released at all. The **Version** job says why.

## Putting a build live

The job uploads a build to GOG. It does not decide what players get. Your game's page in the Developer Portal
and GOG's review decide that, so check the portal after an upload.

If you set `GOG_BRANCH`, the job passes it to the tool, which publishes the build to that branch. The job does not
support a password-protected branch, because that needs a branch password.

## Signing in from a workflow

GOG's documentation for the tool describes signing in with a username and password. It does not describe two-factor
sign-in, access tokens or a separate account for automation. A workflow starts without any saved sign-in, so it has
to sign in each time. Ask your GOG contact how to do this safely for your account, before you rely on the job.

## When the upload fails

| What you see | What it usually means |
| ------------ | --------------------- |
| *These secrets are missing from the release environment* | The named secrets are not in the `release` environment, see step 3. |
| *There is no windows.json, linux.json or macos.json* | The project files are missing in `GOG_PROJECT_DIR`. |
| *has platform "...", but it should be "..."* | The `platform` value in the project file does not match its file name. Use `windows`, `linux` and `osx`. |
| *does not match GOG_PIPELINE_BUILDER_SHA256* | The file at the private address is not the one you made the checksum from. |
| The download fails | The private address expired or is wrong. Make a new link and update the secret. |
| *Pipeline Builder failed for ...* | Read the log above the message. The tool's own message says what GOG refused. |
| A sign-in prompt, or a refused login | The account needs another way to sign in, see [Signing in from a workflow](#signing-in-from-a-workflow). |
| The build is uploaded but players do not get it | Check the game's page and the branch in the Developer Portal. |

The job stops at the first platform that fails, so the platforms after it are not uploaded.

## What the job does with your secrets

- The secrets are available only in the `release` environment, so pull requests cannot read them.
- The job passes the password to the tool on its command line, on a throwaway GitHub runner. GitHub hides the
  value in the logs. Use an account made for uploads, so a leak does little harm.
- The job adds the client secret to a temporary copy of the project file and deletes the copy, and the
  downloaded tool, at the end of the step.
- The script is short, see [`.github/scripts/gog-upload.sh`](../../.github/scripts/gog-upload.sh).

## Turning it off again

Set `DEPLOY_GOG` back to `"false"`. The job is then skipped. You can leave the secrets and the `gog/` folder in
place, or remove them.
