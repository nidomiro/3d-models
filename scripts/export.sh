#!/usr/bin/env bash
# Exports models/<name>/<name>.scad to build/<name>.stl.
# Usage: scripts/export.sh [model]
#   model: folder name or path (`beam-strap-guide`, `models/beam-strap-guide/`); all models if omitted.
# Run from the repository root.
set -euo pipefail

openscad="$(dirname "$0")/openscad.sh"

if [ -n "${1:-}" ]; then
  name="${1%/}"
  names="${name#models/}"
else
  names=$(find models -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
fi

mkdir -p build
for name in $names; do
  src="models/$name/$name.scad"
  [ -f "$src" ] || { echo "skip $name: $src missing" >&2; continue; }
  echo "exporting $src"
  "$openscad" -o "build/$name.stl" "$src"
done
