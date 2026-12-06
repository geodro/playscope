#!/usr/bin/env bash
# Remove playscope. Your config (~/.config/playscope.conf) is left alone.
set -euo pipefail
rm -f "$HOME/.local/bin/playscope"
echo "✅ Removed. Take 'playscope' out of your games' Launch Options too."
