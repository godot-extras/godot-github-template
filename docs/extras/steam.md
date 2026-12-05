# Steam

Optional. Upload each release to Steam, in addition to GitHub and itch.io. It is off by default, and the rest
of the template works without it.

Back to the [docs index](../README.md).

> **Check a Steam upload against a test app first.** The upload script checks the build file, the depots, the
> secrets and gives clear failure messages. Try it on a test app before you use it for your real game.

## What you get

When a release is made (see [Releases](../guides/releases.md)), an **Upload to Steam** job runs after the build. The job:

1. Takes the Windows, Linux and macOS builds from the build job. It unzips the Linux and macOS builds first.
2. Writes a Steam build script with one depot for each platform that has a depot ID.
3. Runs Valve's `steamcmd` with a build account, and uploads.
4. Puts the build live on a branch only if you set `STEAM_BRANCH`. Otherwise it uploads and stops.

The build is labelled with the release version, for example `v1.2.4.57`, so you can match it in Steamworks.

Android and the web build are not uploaded, because Steam has no place for them.

## Before you start

Steam costs money and has its own review. This template does not replace any of it.

- Sign up for [Steamworks](https://partner.steamgames.com/) and pay the Steam Direct fee for the app. At the
  time of writing it is $100 per app. It is not refundable, but Valve pays it back after the app has earned $1,000.
  Check the [current terms](https://partner.steamgames.com/steamdirect/).
- Create the app, then its **depots**. A depot is one set of files that Steam delivers, usually one per
  operating system. Write down the app ID and each depot ID.
- Valve reviews the store page, the builds and the release before the game is public.
  That happens in Steamworks, not in this workflow. See the
  [Steamworks documentation](https://partner.steamgames.com/doc/home).
- Decide which platforms you ship. Windows alone is common. The Steam Deck runs Windows games through Proton,
  so a Linux depot is optional.

## Set it up

### 1. Make a build account

Do not use your own Steam login for automation. In Steamworks, make a separate user for builds and give it
only **Edit App Metadata** and **Publish App Changes To Steam**, for your app only. Valve describes this in
[Uploading to Steam](https://partner.steamgames.com/doc/sdk/uploading), under *Build account*.

### 2. Save a login for the workflow

GitHub cannot type a Steam Guard code. Instead, you log in once on your own computer, and the workflow
reuses the saved login (the `config.vdf` file that `steamcmd` writes).

1. Download [steamcmd](https://developer.valvesoftware.com/wiki/SteamCMD) from Valve and unzip it.
2. In a terminal in that folder, run `steamcmd +login <build-account-name>`. Type the password when asked
   (this keeps it out of your shell history), then the Steam Guard code from the email.
3. Run `steamcmd +login <build-account-name> +quit` again. If it does not ask for a code, the login is saved.
4. Turn `config/config.vdf` into text. In PowerShell, from the steamcmd folder:

   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("config\config.vdf")) | Set-Content steam-login.base64 -NoNewline
   ```

   On Linux or macOS use `base64 < config/config.vdf > steam-login.base64` (on macOS the file is usually in
   `~/Library/Application Support/Steam/config/`).
5. Keep `steam-login.base64` private, because it is a saved login. Do not commit it, and delete it once the
   secret is set. `*.base64` is already in `.gitignore`.

### 3. Add the secrets

Add these three secrets to the `release` environment (see [Settings](../guides/settings.md)), or let
`tools/github-repo-setup/setup.sh` ask for them:

| Secret | Value |
| ------ | ----- |
| `STEAM_USERNAME` | The build account name |
| `STEAM_PASSWORD` | The build account password |
| `STEAM_CONFIG_VDF` | The contents of `steam-login.base64` |

### 4. Fill in the values in `ci.yml`

In the `env` block at the top of `.github/workflows/ci.yml`:

| Value | Set it to |
| ----- | --------- |
| `DEPLOY_STEAM` | `"true"` |
| `STEAM_APP_ID` | Your app ID |
| `STEAM_DEPOT_WINDOWS`, `STEAM_DEPOT_LINUX`, `STEAM_DEPOT_MACOS` | The depot ID for each platform you ship. Leave the others empty. A platform switched off with `BUILD_WINDOWS`, `BUILD_LINUX` or `BUILD_MACOS` has no build, so leave its depot ID empty. If it is set, the upload stops with an error. |
| `STEAM_BRANCH` | Empty to upload only (safest), or the name of a branch you made in Steamworks, for example `beta` |

While `DEPLOY_STEAM` is `true` and `STEAM_APP_ID` is empty, nothing is released at all. The **Version**
job says why.

### 5. Finish in Steamworks

- Add **launch options** for each operating system (Steamworks: your app, *Installation*, *General*). Use the
  file names in the build: the Windows `.exe`, the Linux executable and the macOS `.app`, all named after
  `PROJECT_NAME`. Look inside a build to be sure.
- Create the branch you named in `STEAM_BRANCH`, if you use one.
- Add the store page images. The [`artwork/`](../../artwork/README.md) folder has an Inkscape template for each size
  that Steam asks for.
- After an upload, open the app's **Builds** page. The build appears there with the release version in its
  description.

## Putting a build live

An empty `STEAM_BRANCH` is the default for a reason: the upload then never changes what players get. In
Steamworks, you pick the build for a branch yourself when you are ready.

If you set a branch, the job puts each release live on it. A script cannot set the `default` branch (the one
all players get), and the job refuses it. Use a test branch such as `beta`, and move builds to `default` in
Steamworks. This is a deliberate stop for a human.

## Using Steam features in the game

Uploading only delivers the game. Achievements, the Steam overlay and similar features need the Steamworks API
inside the game. [GodotSteam](https://godotsteam.com/) provides that. Follow its documentation for your Godot
version, and check whether the way you add it works with the standard export templates that this template uses.
While you test, Steam also needs a `steam_appid.txt` file next to the game. Do not ship that file.

## When the upload fails

| What you see | What it usually means |
| ------------ | --------------------- |
| *The STEAM_USERNAME, STEAM_PASSWORD or STEAM_CONFIG_VDF secret is missing* | The secrets are not in the `release` environment, see step 3. |
| *No depot IDs are set* | Fill in at least one `STEAM_DEPOT_*` value. |
| A Steam Guard code is asked for, or *License expired* | The saved login ran out or was refused. Repeat step 2 and replace `STEAM_CONFIG_VDF`. |
| *Access Denied* or a permission error | The build account lacks a permission, or is not allowed on this app. |
| *steamcmd did not report a finished build* | steamcmd ended without an error code, but the upload failed. Read the log above the message. |
| The build is uploaded but players do not get it | `STEAM_BRANCH` is empty. Set the build live in Steamworks. |
| The branch is not found | Create the branch in Steamworks first. |
| It works, then fails weeks later | The saved login expired. Repeat step 2. |

The build account must not be logged in somewhere else at the same time, because Steam can end one of the
sessions. That is another reason to use the account only for the workflow.

## What the job does with your secrets

- The secrets are available only in the `release` environment, so pull requests cannot read them.
- The job passes the password to `steamcmd` on its command line, on a throwaway GitHub runner. GitHub hides the
  value in the logs. Use a dedicated build account with the two permissions above, so a leak does little harm.
- The job downloads `steamcmd` from Valve each time, instead of using a third-party action that would see your
  credentials. The script is short, see [`.github/scripts/steam-upload.sh`](../../.github/scripts/steam-upload.sh).
- The job writes the saved login to the runner and deletes it at the end of the step.

## Turning it off again

Set `DEPLOY_STEAM` back to `"false"`. The job is then skipped. You can leave the secrets in place or remove them.
