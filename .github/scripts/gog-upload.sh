#!/usr/bin/env bash
# Uploads the Windows, Linux and macOS builds to GOG with GOG GALAXY Pipeline Builder.
# Called by the "Upload to GOG" job in .github/workflows/ci.yml, which sets the variables below.
# A platform is uploaded when ${GOG_PROJECT_DIR}/<platform>.json exists (windows, linux or macos).
set -euo pipefail

: "${GOG_PROJECT_DIR:?}" "${EXPORTS_DIR:?}" "${PROJECT_NAME:?}" "${VERSION:?}"
GOG_BRANCH="${GOG_BRANCH:-}"
work="${RUNNER_TEMP:-/tmp}/gog-upload"

missing=()
for name in GOG_USERNAME GOG_PASSWORD GOG_CLIENT_SECRET GOG_PIPELINE_BUILDER_URL; do
    [[ -n "${!name:-}" ]] || missing+=("$name")
done
if [[ ${#missing[@]} -gt 0 ]]; then
    echo "::error::These secrets are missing from the release environment: ${missing[*]}. See docs/extras/gog.md."
    exit 1
fi
if ! command -v jq > /dev/null; then
    echo "::error::jq is not installed on this runner."
    exit 1
fi

platforms=()
for platform in windows linux macos; do
    [[ -f "${GOG_PROJECT_DIR}/${platform}.json" ]] && platforms+=("$platform")
done
if [[ ${#platforms[@]} -eq 0 ]]; then
    echo "::error::There is no windows.json, linux.json or macos.json in ${GOG_PROJECT_DIR}. See docs/extras/gog.md."
    exit 1
fi

# The work folder holds the client secret in the project files, so it is always removed.
rm -rf "$work"
mkdir -p "$work"
trap 'rm -rf "$work"' EXIT

# The tool can only be downloaded from the GOG Developer Portal, so it comes from a private address you keep.
pipeline="$work/GOGGalaxyPipelineBuilder"
curl -fsSL --retry 3 -o "$pipeline" "$GOG_PIPELINE_BUILDER_URL"
if [[ -n "${GOG_PIPELINE_BUILDER_SHA256:-}" ]]; then
    echo "${GOG_PIPELINE_BUILDER_SHA256}  ${pipeline}" | sha256sum --check --status || {
        echo "::error::The downloaded Pipeline Builder does not match GOG_PIPELINE_BUILDER_SHA256."
        exit 1
    }
fi
chmod +x "$pipeline"

for platform in "${platforms[@]}"; do
    echo "::group::GOG ${platform}"
    # A platform switched off with BUILD_WINDOWS, BUILD_LINUX or BUILD_MACOS has no build.
    case "$platform" in
        windows) build_file="${EXPORTS_DIR}/windows/${PROJECT_NAME}.exe"; switch=BUILD_WINDOWS ;;
        linux) build_file="${EXPORTS_DIR}/linux/${PROJECT_NAME}.zip"; switch=BUILD_LINUX ;;
        macos) build_file="${EXPORTS_DIR}/macos/${PROJECT_NAME}.zip"; switch=BUILD_MACOS ;;
    esac
    if [[ ! -s "$build_file" ]]; then
        echo "::error::${GOG_PROJECT_DIR}/${platform}.json exists, but there is no ${platform} build. Set ${switch} to \"true\" in the env block of .github/workflows/ci.yml, or delete the file."
        exit 1
    fi
    content="$work/content/${platform}"
    mkdir -p "$content"
    case "$platform" in
        windows) cp -R "${EXPORTS_DIR}/windows/." "$content" ;;
        linux) unzip -q "${EXPORTS_DIR}/linux/${PROJECT_NAME}.zip" -d "$content" ;;
        macos) unzip -q "${EXPORTS_DIR}/macos/${PROJECT_NAME}.zip" -d "$content" ;;
    esac

    # GOG calls the macOS platform "osx".
    expected="$platform"
    [[ "$platform" == macos ]] && expected=osx
    declared=$(jq -r '.project.platform' "${GOG_PROJECT_DIR}/${platform}.json")
    if [[ "$declared" != "$expected" ]]; then
        echo "::error::${GOG_PROJECT_DIR}/${platform}.json has platform \"${declared}\", but it should be \"${expected}\"."
        exit 1
    fi

    # The secret is added here, so it never has to be committed. Every depot points at the exported build,
    # so use one depot per platform.
    project="$work/${platform}.json"
    jq --arg secret "$GOG_CLIENT_SECRET" --arg folder "$content" \
        '.project.clientSecret = $secret | (.project.products[].depots[].folder) = $folder' \
        "${GOG_PROJECT_DIR}/${platform}.json" > "$project"

    args=(build-game "$project" --silent --version "$VERSION" --output "$work/build-${platform}"
        --username "$GOG_USERNAME" --password "$GOG_PASSWORD")
    if [[ -n "$GOG_BRANCH" ]]; then
        args+=(--branch "$GOG_BRANCH")
    fi
    if ! "$pipeline" "${args[@]}"; then
        echo "::error::Pipeline Builder failed for ${platform}. See docs/extras/gog.md#when-the-upload-fails."
        exit 1
    fi
    echo "::endgroup::"
done

echo "Uploaded build ${VERSION} for: ${platforms[*]}. Check the GOG Developer Portal before it goes to players."
