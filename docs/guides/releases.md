# Versions, releases and Android

How version numbers are chosen, how releases happen, how to sign for Android and how to update Godot.

Back to the [docs index](../README.md).

## Versions and releases

How a run decides what to do:

```mermaid
flowchart TD
    start(["A run starts"]):::step --> main{"Push to main, or manual run<br/>on main with Publish?"}:::gate
    main -- "no" --> nopub["Build only<br/>version = latest tag + run number"]:::stop
    main -- "yes" --> blocked{{"Release blocked?<br/>AUTO_PUBLISH off,<br/>placeholder name,<br/>or increment:none"}}:::gate
    blocked -- "yes" --> nopub
    blocked -- "no" --> size{"Which marker is in any commit<br/>since the last release?"}:::gate
    size -- "major" --> major["Next major<br/>1.2.3 to 2.0.0"]:::build
    size -- "minor" --> minor["Next minor<br/>1.2.3 to 1.3.0"]:::build
    size -- "none found" --> patch["Next patch<br/>1.2.3 to 1.2.4"]:::build
    major --> stale
    minor --> stale
    patch --> stale
    stale{"A re-run of a commit that<br/>is no longer the tip of main?"}:::gate
    stale -- "yes" --> nopub
    stale -- "no" --> publish["Tag, GitHub release<br/>and itch.io upload"]:::publish
    classDef step fill:#cfe2ff,stroke:#2f6fdc,color:#0b2447
    classDef build fill:#ffe8a3,stroke:#c28a00,color:#3d2c00
    classDef publish fill:#c9f0d3,stroke:#2e9e57,color:#0b3320
    classDef gate fill:#e3d7ff,stroke:#7a56d6,color:#24104f
    classDef stop fill:#e5e7eb,stroke:#6b7280,color:#1f2937
    classDef secret fill:#ffd6d6,stroke:#d33333,color:#4a0d0d
    classDef zone fill:transparent,stroke:#8a8f98,stroke-dasharray:5 4
```

On a push to `main` (or a manual run with **Publish** ticked):

| Commit message contains | New tag from `v1.2.3` | Published? |
| ----------------------- | --------------------- | ---------- |
| nothing | `v1.2.4` | Yes |
| `[increment:minor]` | `v1.3.0` | Yes |
| `[increment:major]` | `v2.0.0` | Yes |
| `[increment:none]` | none | No: builds only |

- The markers are read from the commit message on `main`. With squash merging, that message is the
  pull request title and description **only if** the repository's squash setting is **Pull request title
  and description** (**Settings → General → Pull Requests**). With GitHub's default setting, a pull
  request with one commit uses that commit's message, and GitHub ignores the pull request description.
  The setup script sets this. If you are unsure, put the marker in your commit message as well.
- Matching ignores case and allows a space after the colon. The workflow reads `[increment:none]` only from
  the commit that was pushed, and it wins over everything else. A manual run with **Publish**
  ticked ignores it.
- The workflow reads `[increment:major]` and `[increment:minor]` from **every commit since the last release
  tag**, and the biggest one wins. So a marker is not lost when GitHub skips a run (see below)
  or when a push contains several commits. With squash merging, each commit is a pull request
  title **and description**, so do not paste the list of markers into a description by accident.
  The pull request template deliberately does not contain them.
- The version shown in the game and sent to itch.io is the tag plus the workflow run number,
  for example `v1.2.4.57`. Builds that are not releases use the latest tag, for example `v1.2.3.58`
  (the dots matter: macOS rejects other characters in a version number).
- Nothing is tagged or published while `PROJECT_NAME` in `ci.yml` is still the placeholder `godot-template`,
  so the first run on a brand new repository only builds. The same applies while `DEPLOY_ITCH` is `true` and
  `ITCHIO_USERNAME` in `ci.yml` is still the placeholder `your-itch-username`, or while `DEPLOY_STEAM` is `true`
  and `STEAM_APP_ID` is empty, or while `DEPLOY_GOG` is `true` and the files in `gog/` are missing or still have
  `REPLACE_` values. The **Version** job shows a warning. This stops a half-configured repository from
  publishing a release.
- The template repository itself is not built on every push, because GitHub marks it as a template. You can
  still start a run there by hand from the Actions tab.
- Runs on `main` queue one after another. If several pushes arrive while one run is active, GitHub
  keeps only the newest waiting run, so a commit in the middle may never get its own release.
  Its changes and markers still go into the next release.
- Re-running a workflow on a commit that already has a `vX.Y.Z` tag reuses that tag instead of
  making a new one. Re-running only failed jobs reuses the same version.
- Re-running an **old** commit cannot roll the game back. If the commit is no longer the tip of
  `main`, the re-run builds but does not publish. The same check applies when you re-run only the failed jobs:
  each upload job (itch.io, Steam, GOG, GitHub Pages and the GitHub release) stops with an error if the commit is no longer the tip of
  `main`. The release job also refuses to touch a tag that
  belongs to another commit. This can happen if a run failed before it created its tag and a later
  push picked the same version. Re-run the newest commit instead.
- To undo a release, delete the release and the tag on GitHub, but only if nobody has used it. The
  next run bases its version on the highest remaining tag. You have to handle itch.io builds on
  itch.io.

## Release types

`RELEASE_TYPE` in the `env` block sets what kind of GitHub release a run makes. It is one of three values:

| Value | What you get |
| ----- | ------------ |
| `"release"` | A normal release. This is the default. |
| `"prerelease"` | A release marked as a pre-release on GitHub. It is not shown as the latest release. |
| `"draft"` | A draft. Only people who can write to the repository can see it, until you publish it on GitHub. It has no tag until then. |

Things to know about drafts:

- To publish a draft, open it on the **Releases** page, check the notes and files, and select **Publish release**.
  GitHub then creates the tag on the commit that was built.
- The announcement is skipped for drafts, see [Customising](../extras/customizing.md#announce-a-release-on-discord-or-slack).
- The stores (itch.io, Steam and GOG) are still uploaded. A draft holds back only the GitHub release. If you want
  to hold everything back, switch the stores off (`DEPLOY_ITCH`, `DEPLOY_STEAM` and `DEPLOY_GOG`) as well.
- A re-run for the same commit replaces its own draft.
- If a draft for the same version already exists for another commit, for example because you merged again
  before you published the draft, the release job fails with the message "A draft release for vX already
  exists for another commit". It does not replace the draft, because that could destroy notes you edited.
  Publish the draft or delete it on the **Releases** page, then re-run the workflow.
- A wrong value stops the run in the Version job, with the message "RELEASE_TYPE must be release, prerelease or draft".

## Android

Android is off by default because a release build needs a signing key.

1. Create the key: see [tools/android-keystore/README.md](../../tools/android-keystore/README.md).
   Back it up. A lost key means you cannot update an app you published with it.
2. Add the secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_ALIAS` and
   `ANDROID_KEYSTORE_PASSWORD` to the **`release` environment**, by hand or with
   `bash tools/github-repo-setup/setup.sh`. On a private repository, check what your plan allows, see [Plans and private repositories](settings.md#plans-and-private-repositories).
3. Set `BUILD_ANDROID: "true"` in `ci.yml`.
4. Check that your `android` preset has a valid bundle identifier and that the export path ends
   in `<PROJECT_NAME>.apk`.

Releases (a push to `main` without `[increment:none]`, or a manual publish) are built by the
separate **Android release build** job. That job signs with your key and fails if the secrets are
missing. All other builds use the debug key from the image in the normal **Export** job, so they
need no secrets, and the APK they make is for testing only. The Android version code is the
workflow run number, so every build is newer than the one before.

The image's Android SDK (platform 33, build tools 33.0.2, NDK 25.2.9519653) is older than the one the Godot 4.7
documentation lists (platform 35, build tools 35.0.1, NDK 28.1.13356709). It works with the template's Android
preset, which exports an APK without the Gradle build. A Gradle build, which an AAB needs, will probably need a
newer SDK. Your options are to wait for a newer image or build your own.
See [Exporting for Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html).
For Google Play, which needs an AAB, see [Other stores](../extras/other-stores.md).

## Updating Godot or the build image

The image is pinned by tag **and** digest, in every job that uses it (`tests`, `build`, `android-release` and `itch`, and any
  check job you added). This way, a changed upstream tag cannot change your builds without a commit. The build also
fails if the project's Godot version does not match the image, so update both together in one
pull request, and tell the team to upgrade their editors.

1. Pick the new tag on [Docker Hub](https://hub.docker.com/r/barichello/godot-ci/tags),
   for example `4.8`.
2. Get its digest:

   ```bash
   podman pull docker.io/barichello/godot-ci:4.8
   podman inspect --format '{{.Digest}}' docker.io/barichello/godot-ci:4.8
   ```

3. Replace all `image:` lines in `ci.yml` with `barichello/godot-ci:4.8@sha256:<digest>`.
4. Open the project in the new Godot version so `config/features` changes, and commit that change.
5. Update the Godot badge in the README and the version in your team notes. Run
   `bash tools/local-export/run.sh`, then open a pull request and let the exports run before you
   merge.

Dependabot updates the actions in the workflow, not this image.
