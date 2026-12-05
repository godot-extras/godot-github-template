#!/usr/bin/env bash
# Uploads the Windows, Linux and macOS builds to Steam with Valve's steamcmd.
# Called by the "Upload to Steam" job in .github/workflows/ci.yml, which sets the variables below.
# Only platforms with a depot ID are uploaded. Nothing goes live unless STEAM_BRANCH is set.
set -euo pipefail

: "${STEAM_APP_ID:?STEAM_APP_ID is empty. Set it in the env block of .github/workflows/ci.yml.}"
: "${EXPORTS_DIR:?}" "${PROJECT_NAME:?}" "${VERSION:?}"
STEAM_DEPOT_WINDOWS="${STEAM_DEPOT_WINDOWS:-}"
STEAM_DEPOT_LINUX="${STEAM_DEPOT_LINUX:-}"
STEAM_DEPOT_MACOS="${STEAM_DEPOT_MACOS:-}"
STEAM_BRANCH="${STEAM_BRANCH:-}"
work="${RUNNER_TEMP:-/tmp}/steam-upload"

if [[ -z "${STEAM_USERNAME:-}" || -z "${STEAM_PASSWORD:-}" || -z "${STEAM_CONFIG_VDF:-}" ]]; then
    echo "::error::The STEAM_USERNAME, STEAM_PASSWORD or STEAM_CONFIG_VDF secret is missing from the release environment. See docs/extras/steam.md."
    exit 1
fi
if [[ -z "$STEAM_DEPOT_WINDOWS$STEAM_DEPOT_LINUX$STEAM_DEPOT_MACOS" ]]; then
    echo "::error::No depot IDs are set. Set STEAM_DEPOT_WINDOWS, STEAM_DEPOT_LINUX or STEAM_DEPOT_MACOS in the env block of .github/workflows/ci.yml."
    exit 1
fi
if [[ "$STEAM_BRANCH" == default ]]; then
    echo "::error::Steam does not let a build script set the default branch live. Use another branch, or leave STEAM_BRANCH empty and set the build live in Steamworks."
    exit 1
fi

rm -rf "$work"
mkdir -p "$work/content" "$work/output"

# One folder per depot. Linux and macOS are exported as zip files, which Steam cannot use as they are.
depots=""
add_depot() {
    local id="$1" folder="$2"
    depots+="    \"${id}\"
    {
      \"FileMapping\"
      {
        \"LocalPath\" \"${folder}/*\"
        \"DepotPath\" \".\"
        \"recursive\" \"1\"
      }
    }
"
}
# A depot needs its build. A platform switched off with BUILD_WINDOWS, BUILD_LINUX or BUILD_MACOS has none.
need_build() {
    if [[ ! -s "$3" ]]; then
        echo "::error::A $1 depot ID is set, but there is no $1 build. Set $2 to \"true\" in the env block of .github/workflows/ci.yml, or leave the $1 depot ID empty."
        exit 1
    fi
}
if [[ -n "$STEAM_DEPOT_WINDOWS" ]]; then
    need_build Windows BUILD_WINDOWS "${EXPORTS_DIR}/windows/${PROJECT_NAME}.exe"
    cp -R "${EXPORTS_DIR}/windows" "$work/content/windows"
    add_depot "$STEAM_DEPOT_WINDOWS" windows
fi
if [[ -n "$STEAM_DEPOT_LINUX" ]]; then
    need_build Linux BUILD_LINUX "${EXPORTS_DIR}/linux/${PROJECT_NAME}.zip"
    mkdir "$work/content/linux"
    unzip -q "${EXPORTS_DIR}/linux/${PROJECT_NAME}.zip" -d "$work/content/linux"
    add_depot "$STEAM_DEPOT_LINUX" linux
fi
if [[ -n "$STEAM_DEPOT_MACOS" ]]; then
    need_build macOS BUILD_MACOS "${EXPORTS_DIR}/macos/${PROJECT_NAME}.zip"
    mkdir "$work/content/macos"
    unzip -q "${EXPORTS_DIR}/macos/${PROJECT_NAME}.zip" -d "$work/content/macos"
    add_depot "$STEAM_DEPOT_MACOS" macos
fi

cat > "$work/app_build.vdf" <<EOF
"AppBuild"
{
  "AppID" "${STEAM_APP_ID}"
  "Desc" "${VERSION}"
  "ContentRoot" "${work}/content/"
  "BuildOutput" "${work}/output/"
  "SetLive" "${STEAM_BRANCH}"
  "Depots"
  {
${depots}  }
}
EOF
echo "Build script:"
cat "$work/app_build.vdf"

# Valve's own steamcmd. The runner image already has the 32-bit runtime it needs.
mkdir "$work/steamcmd"
curl -fsSL --retry 3 https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz \
    | tar -xz -C "$work/steamcmd"

# The saved login (from tools/steam-login/create.sh) replaces the Steam Guard code prompt.
mkdir -p "$HOME/Steam/config"
printf '%s' "$STEAM_CONFIG_VDF" | base64 -d > "$HOME/Steam/config/config.vdf"
trap 'rm -f "$HOME/Steam/config/config.vdf"' EXIT

log="$work/steamcmd.log"
set +e
"$work/steamcmd/steamcmd.sh" \
    +@ShutdownOnFailedCommand 1 \
    +@NoPromptForPassword 1 \
    +login "$STEAM_USERNAME" "$STEAM_PASSWORD" \
    +run_app_build "$work/app_build.vdf" \
    +quit 2>&1 | tee "$log"
status=${PIPESTATUS[0]}
set -e

if [[ "$status" -ne 0 ]]; then
    echo "::error::steamcmd failed with exit code $status. See docs/extras/steam.md#when-the-upload-fails."
    exit 1
fi
# steamcmd can finish without an error code after a failed upload, so check its message too.
if ! grep -q "Successfully finished AppID ${STEAM_APP_ID} build" "$log"; then
    echo "::error::steamcmd did not report a finished build. See docs/extras/steam.md#when-the-upload-fails."
    exit 1
fi
if [[ -n "$STEAM_BRANCH" ]]; then
    echo "Uploaded build ${VERSION} and set it live on the '${STEAM_BRANCH}' branch."
else
    echo "Uploaded build ${VERSION}. It is not live: pick it for a branch in Steamworks."
fi
