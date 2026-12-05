# Android Keystore File

This step is optional, but useful.

> The generated keystore is unique to your project or studio.  
> Do not commit it to source control.  
> Store it securely for future releases.  

1. Run the `create.sh` script.
    - Use a container. The command below is the Git Bash version.
    - End the keystore filename with `.keystore`. The `.gitignore` file already ignores that extension.

    Command:
    ```bash
    MSYS_NO_PATHCONV=1 docker run --rm -it -v "$(pwd):/work" -w /work eclipse-temurin:17-jdk \
    bash -c "bash tools/android-keystore/create.sh"
    ```

    Example Output:
    ```bash
    Keystore file name [release.keystore]: my-game-release.keystore
    Key alias [release]: my-game
    Organization name: My Game Studio

    Creating:
      File:  /work/tools/android-keystore/my-game-release.keystore
      Alias: my-game
      Org:   My Game Studio

    Keystore password: 
    Generating 4,096 bit RSA key pair and self-signed certificate (SHA384withRSA) with a validity of 10,000 days
            for: CN=My Game Studio
    [Storing /work/tools/android-keystore/my-game-release.keystore]

    Created /work/tools/android-keystore/my-game-release.keystore

    Created base64 file:
      /work/tools/android-keystore/my-game-release.keystore.base64

    Remember:
      - Do not commit /work/tools/android-keystore/my-game-release.keystore
      - Do not commit /work/tools/android-keystore/my-game-release.keystore.base64

    CI/CD Values:
      ANDROID_KEYSTORE_BASE64=<contents of /work/tools/android-keystore/my-game-release.keystore.base64>
      ANDROID_KEYSTORE_ALIAS=my-game
      ANDROID_KEYSTORE_PASSWORD=<your password>
    ```

2. Create the GitHub secrets

    **Settings → Environments → release → Add environment secret**, once for each. Create the
    `release` environment first if it does not exist, and limit it to the `main` branch.

    | Name | Value |
    | ---- | ----- |
    | `ANDROID_KEYSTORE_BASE64` | The contents of the `*.base64` file made by the script |
    | `ANDROID_KEYSTORE_ALIAS` | The alias you entered |
    | `ANDROID_KEYSTORE_PASSWORD` | The keystore password (the script does not print it) |

    Or run `bash tools/github-repo-setup/setup.sh`, which asks for these values and sets the secrets
    with the GitHub CLI.

3. Set `BUILD_ANDROID` to `"true"` in `.github/workflows/ci.yml`.

Releases are signed with this keystore, in a separate job that runs in the `release` environment. Pull
requests and other builds use the debug key that comes with the build image, so they need no secrets.

Back up the keystore somewhere safe. If you lose it, you cannot update an app that you already
published with it.
