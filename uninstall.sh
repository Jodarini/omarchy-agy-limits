#!/usr/bin/env bash
set -euo pipefail

BIN_FILE="$HOME/.local/bin/omarchy-agy-patch-limits"
SYSTEMD_DIR="$HOME/.config/systemd/user"

systemctl --user disable --now omarchy-agy-limits.path 2>/dev/null || true
rm -f "$SYSTEMD_DIR/omarchy-agy-limits.path" "$SYSTEMD_DIR/omarchy-agy-limits.service" "$BIN_FILE"
systemctl --user daemon-reload

echo "Removed omarchy-agy-patch-limits and its systemd user units."
echo "Note: ~/.config/omarchy/plugins/devmercenario.antigravity was left untouched."
