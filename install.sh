#!/usr/bin/env bash
# Install playscope into ~/.local/bin, which Steam has on its PATH.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.local/bin"

command -v gamescope >/dev/null || { echo "✗ gamescope is not installed — install it from your distro first." >&2; exit 1; }

mkdir -p "$DEST"
install -m 755 "$SRC/playscope" "$DEST/playscope"

echo "✅ Installed to $DEST/playscope"
echo "   In Steam: game → Properties → Launch Options →  playscope %command%"
