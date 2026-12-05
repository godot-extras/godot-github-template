# Publishing somewhere other than itch.io

The template builds web, Linux, Windows, macOS and (optionally) Android, and publishes to itch.io and a
GitHub release. This page lists what the template does **not** do for other stores, and where to start if you
want to add them.

Back to the [docs index](../README.md).

Store rules change often. Read each store's own pages before you plan, and treat the points below as a
starting list, not as instructions.

| Where | Does the template do it? | What you would need to add |
| ----- | ------------------------ | -------------------------- |
| itch.io | Yes | Nothing. See [Start a new game](../getting-started/new-game.md). |
| GitHub release | Yes | Nothing. The release has a download for every platform. |
| Google Play | No | An Android App Bundle (AAB) instead of an APK, a Gradle build, a signing key and an upload step. |
| Steam | Optional | A Steamworks account and a build account. The upload job is built in but off, see [Steam](steam.md). |
| GOG | Optional | A GOG Developer Portal account, which GOG gives to accepted games. The upload job is built in but off, see [GOG](gog.md). |
| Apple App Store | No | A Mac with Xcode, an Apple developer account and an Xcode project export. |
| Your own web page | Partly | The web build is in the release, see [Customising](customizing.md#publish-the-web-build-on-github-pages). |

## Google Play

Godot's [Android page](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)
says that new apps uploaded to Google Play must be an **AAB** file, and that exporting one needs the
[Gradle build for Android](https://docs.godotengine.org/en/stable/tutorials/export/android_gradle_build.html).
Uploads must also be signed with a non-debug keystore.

What that means for this template:

- The Android preset exports an **APK** with `gradle_build/use_gradle_build=false`. An APK is good for itch.io
  and for sideloading, but Google Play does not accept it for a new app.
- Turning on the Gradle build installs an Android build template into your project folder as `android/`.
  The template's `project/.gitignore` ignores `/android/`, so you would change that and commit the folder.
- You would add an AAB export and a step that uploads it to the Play Console, either by hand or with
  a tool. The signing key setup in [Android](../guides/releases.md#android) uses the same idea.
- Google has its own review, account and policy steps that no workflow can do for you.

See the [Play Console](https://play.google.com/console/about/) and Android's
[App Bundle guide](https://developer.android.com/guide/app-bundle).

## Steam

The template has an optional job that uploads the Windows, Linux and macOS builds with Valve's `steamcmd`.
It is off by default. See [Steam](steam.md) for the setup, the costs and the caveats. Steam features inside
the game, such as achievements, need [GodotSteam](https://godotsteam.com/) or similar, which the template
does not add.

## GOG

The template has an optional job that uploads the Windows, Linux and macOS builds with GOG's Pipeline Builder. It is
off by default. GOG chooses its games and gives the tool only to accepted developers, so see [GOG](gog.md) for what
you need first.

## Apple App Store and iOS

Godot's [iOS page](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html) says that
the iOS export produces an Xcode project, which you build and sign on a Mac. The template runs on Linux
and does not do that. The macOS build it makes is **not signed or notarised**. Godot's macOS page has
sections on signing and notarising, including from Linux, if you want to add that.

## Choose one store first

Each extra store adds secrets, accounts and rules to look after. Release on one store well, then add the
next when you need it. If you add a store, put its credentials in the `release` environment, keep the upload
in its own release-only job, and note it in [For people who maintain the template](../about/maintainers.md).
