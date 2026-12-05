#!/usr/bin/env bash
# Formats the GDScript files of your game with gdformat, and leaves addons and Godot's cache alone.
# The CI job "GDScript format" runs this script with --check, so what you run here is what CI checks.
#
#   bash tools/gdscript-format/run.sh            format the files (changes them)
#   bash tools/gdscript-format/run.sh --check    only report files that need formatting (changes nothing)
#
# Needs gdformat: pip install "gdtoolkit==4.5.0" (use the version in .github/workflows/ci.yml).
# The project folder is GODOT_PROJECT_DIR if it is set, and "project" if not.
set -euo pipefail

mode=()
case "${1:-}" in
    "") ;;
    --check) mode=(--check) ;;
    *)
        echo "Usage: bash tools/gdscript-format/run.sh [--check]"
        exit 2
        ;;
esac

project_dir="${GODOT_PROJECT_DIR:-project}"

if ! command -v gdformat >/dev/null 2>&1; then
    echo "Error: gdformat is not installed. Run: pip install \"gdtoolkit==4.5.0\""
    exit 1
fi
if [[ ! -d "$project_dir" ]]; then
    echo "Error: the folder '$project_dir' does not exist. Run this from the repository root, or set GODOT_PROJECT_DIR."
    exit 1
fi

# Addons and Godot's cache are not your code, so they are left out.
mapfile -d '' files < <(find "$project_dir" -name '*.gd' -not -path '*/addons/*' -not -path '*/.godot/*' -print0)
if [[ "${#files[@]}" -eq 0 ]]; then
    echo "No GDScript files to check."
    exit 0
fi

# ${mode[@]+...} keeps an empty array working in older versions of bash.
gdformat ${mode[@]+"${mode[@]}"} "${files[@]}"
