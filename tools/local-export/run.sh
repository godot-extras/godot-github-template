#!/usr/bin/env bash
# Export the project locally in the same container image the GitHub workflow uses.
#
# Usage: tools/local-export/run.sh [preset ...]
#   With no arguments it exports html, linux, windows and macos, plus android when
#   BUILD_ANDROID is "true" in the workflow. Android uses the debug key from the image.
#
# Needs podman or docker. Set CONTAINER_RUNTIME to choose one.
# Output goes to the exports folder. The image is about 2.6 GB on the first run.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../.."
WORKFLOW=".github/workflows/ci.yml"

# Stop Git Bash on Windows from rewriting the container paths.
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL="*"

runtime="${CONTAINER_RUNTIME:-$(command -v podman || command -v docker || true)}"
if [[ -z "$runtime" ]]; then
    echo "Error: install podman or docker, or set CONTAINER_RUNTIME."
    exit 1
fi

workflow_value() {
    sed -n -E "s/^  $1:[[:space:]]*\"?([^\"#]*)\"?.*/\1/p" "$WORKFLOW" | head -n1 | sed -E 's/[[:space:]]+$//'
}

image=$(sed -n -E 's/^[[:space:]]+image:[[:space:]]*//p' "$WORKFLOW" | head -n1 | tr -d '"'"'"' ')
project_dir=$(workflow_value GODOT_PROJECT_DIR)
build_android=$(workflow_value BUILD_ANDROID)
exports_dir=$(workflow_value EXPORTS_DIR)

if [[ -z "$image" || -z "$project_dir" ]]; then
    echo "Error: could not read the image or GODOT_PROJECT_DIR from $WORKFLOW."
    exit 1
fi

if [[ $# -gt 0 ]]; then
    presets="$*"
else
    presets="html linux windows macos"
    [[ "$build_android" == "true" ]] && presets="$presets android"
fi

echo "Image:   $image"
echo "Project: $project_dir"
echo "Presets: $presets"
echo

# Git Bash on Windows needs a Windows-style path for the mount.
host_dir="$PWD"
if command -v cygpath >/dev/null 2>&1; then
    host_dir=$(cygpath -m "$PWD")
fi

"$runtime" run --rm \
    --security-opt label=disable \
    -e PRESETS="$presets" \
    -e PROJECT_DIR="$project_dir" \
    -e EXPORTS_DIR="${exports_dir:-exports}" \
    -v "$host_dir:/work" -w /work \
    "$image" bash -c '
        set -uo pipefail
        status=0
        export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=/root/debug.keystore
        export GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey
        export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android
        cd "/work/$PROJECT_DIR"
        # Godot does not always create the folders the presets export into.
        grep -E "^export_path=\"" export_presets.cfg | sed -E "s/^export_path=\"(.*)\"\$/\1/" | while read -r path; do
            [ -n "$path" ] && mkdir -p "$(dirname "$path")"
        done
        godot --headless --import || status=1
        for preset in $PRESETS; do
            echo "=== Export $preset"
            godot --headless --export-release "$preset" || status=1
        done
        # Give the files back to the host user, they were created as root.
        chown -R "$(stat -c %u:%g /work)" "/work/$EXPORTS_DIR" "/work/$PROJECT_DIR/.godot" 2>/dev/null || true
        exit $status
    '

echo
echo "Done. Check the exports folder."
