#!/usr/bin/env bash
# Finds OpenSCAD and runs it with the given arguments.
# Lookup order: $OPENSCAD (command, may contain arguments), `openscad` in PATH,
# Flatpak app org.openscad.OpenSCAD.
set -euo pipefail

if [ -n "${OPENSCAD:-}" ]; then
  # shellcheck disable=SC2086 # word splitting is intended: $OPENSCAD may carry arguments
  exec $OPENSCAD "$@"
fi

if command -v openscad >/dev/null; then
  exec openscad "$@"
fi

if command -v flatpak >/dev/null && flatpak info org.openscad.OpenSCAD >/dev/null 2>&1; then
  # grant access to the working directory, the sandbox may not see it otherwise
  exec flatpak run --filesystem="$PWD" org.openscad.OpenSCAD "$@"
fi

echo "OpenSCAD not found: install it (package manager or Flatpak org.openscad.OpenSCAD) or set OPENSCAD" >&2
exit 1
