# Recovery: when something goes wrong

Steps for the problems that cost the most. Read the section you need and do not guess: some mistakes are
permanent.

Back to the [docs index](../README.md).

## A secret leaked or someone with access left

Treat a leaked or possibly leaked secret as spent. Replace it. Do not just hide it.

| Secret | What to do |
| ------ | ---------- |
| itch.io API key (`BUTLER_API_KEY`) | On itch.io, open **Settings → API keys** and revoke the key. Make a new key. Update `BUTLER_API_KEY` in **Settings → Environments → release**. Check your itch.io project for uploads you did not make. |
| Android keystore password | If only the password leaked and not the file, change the password inside the keystore (`keytool -storepasswd -keystore release.keystore`, and `keytool -keypasswd` for the key if it has its own). Then make a new base64 copy and update `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD`. If you change only the secret, signing fails. If the keystore file itself leaked, see [Lost or leaked Android keystore](#lost-or-leaked-android-keystore). |
| Steam build account (`STEAM_USERNAME`, `STEAM_PASSWORD`, `STEAM_CONFIG_VDF`) | Change the build account's password in Steamworks, log in again with `steamcmd` to make a new saved login, and update all three secrets, see [Steam](../extras/steam.md#2-save-a-login-for-the-workflow). Check Steamworks for builds you did not upload. |
| GOG upload account (`GOG_USERNAME`, `GOG_PASSWORD`, `GOG_CLIENT_SECRET`) | Change the account password, ask GOG to issue a new client secret in the Developer Portal, and update the secrets, see [GOG](../extras/gog.md). If the private address of the Pipeline Builder leaked, make a new one and update `GOG_PIPELINE_BUILDER_URL`. Check the portal for builds you did not upload. |
| Release announcement webhook (`ANNOUNCE_WEBHOOK_URL`) | Delete the webhook in Discord or Slack, where you made it, make a new one and update the `ANNOUNCE_WEBHOOK_URL` secret in **Settings → Environments → release**. |
| Other tokens | Delete the token where you made it, make a new one and update the secret. |
| A person with admin access left | Remove them from the repository and the organisation, then replace every secret they could have read. |

The repository does not store secrets, so you do not need to rewrite history. If someone pasted a secret
into a commit, an issue or a log, treat it as leaked: revoke it first, then remove the text.

## Lost or leaked Android keystore

An Android app is tied to the key that signed it. **You cannot replace a lost key for an app that is already
published.**

- **You have the file, but it leaked.** Make a new keystore with `tools/android-keystore/create.sh`. If you
  sideload the app or publish it only on itch.io, players must install the new build as a new app. For Google
  Play, ask Google about key changes, see the
  [Play Console help](https://play.google.com/console/about/).
- **You lost the file.** If you used Google Play's app signing, Google holds the real signing key, and you can
  ask for a new upload key. Otherwise you cannot update the old app. Publish a new app with a new package
  name.
- **Prevention.** Keep the keystore and its password in a shared password manager, plus one offline backup.
  See [Secrets and ownership](team.md#secrets-and-ownership).

## A release went out that should not have

**Nobody has used it yet.** Delete the GitHub release and its tag (on the release page, then in the tags
list), and push a fix. The next release works out its version from the highest remaining tag. The itch.io
builds stay on itch.io. Push a corrected build, or mark the page as draft while you fix it.

**People may have used it.** Do not delete anything. Revert the pull request, merge the revert and release
again. A new version replaces the old one on itch.io, and the old release stays in the history.

**The release has the wrong version number.** The number comes from the last tag and the markers in the
commits, see [Versions and releases](releases.md#versions-and-releases). If nobody used the release, delete it
and its tag, then release again with the right marker. If people did use it, leave it and carry on from there.

## A release stopped halfway

The itch.io upload and the GitHub release are separate jobs. One can finish while the other fails.

1. Open the run on the **Actions** tab and find the job that failed.
2. Fix the cause (a missing secret, an itch.io page that does not exist, a rule that blocks tags).
3. Use **Re-run failed jobs**. The run keeps its version, so the part that already finished is not repeated.

If the message says `Tag vX already points to ..., not to this commit`, a different run took the version
first. Re-run the workflow for the newest commit on `main` instead.

## `main` is broken, and every merge fails

1. Stop new releases: set the repository variable `AUTO_PUBLISH` to `false`.
2. Revert the pull request that broke `main`, or fix it forward in a small pull request.
3. Check that the builds on `main` are green again.
4. Set `AUTO_PUBLISH` back, or release by hand from the **Actions** tab.

See [Releasing](team.md#releasing).

## The build image disappeared or changed

The workflow pins the build image by tag and by digest. If the maintainer removes that image, the jobs fail
with a message like `manifest unknown` when they try to pull it.

1. Pick a tag that still exists on [Docker Hub](https://hub.docker.com/r/barichello/godot-ci/tags), ideally
   with the same Godot version.
2. Get its digest and update every `image:` line, see
   [Updating Godot](releases.md#updating-godot-or-the-build-image).
3. If you can no longer rely on the image, build your own from the project's Dockerfile and host it in a
   registry you control, see [Caveats and risks](risks.md).

## The workflow stopped running

- **No runs at all.** Open the **Actions** tab. GitHub switches scheduled (`cron`) workflows off after 60 days without
  activity in a public repository. Push and pull request triggers stay on. If a workflow is disabled, enable it, see
  [Disabling and enabling a workflow](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/disable-and-enable-workflows).
- **Runs wait forever.** Either a required reviewer has not approved the `release` environment, or a fork pull
  request needs approval.
- **Runs fail before any step.** Check the build minutes and storage in **Settings → Billing**. Without a payment
  method on file, GitHub blocks jobs once you use up the included time for private repositories.

## You accidentally made the repository public (or private)

Visibility is under **Settings → General → Danger Zone**. Making a repository public publishes its history.
Check that you never committed a secret, and rotate any that you did. Making the repository private again does
not undo copies that someone already made.

## You lost access to the repository

If the owner left, an organisation owner can add themselves. For a personal repository, the owner has to
transfer it to someone. Write down who owns the repository and the itch.io project. See
[Secrets and ownership](team.md#secrets-and-ownership).
