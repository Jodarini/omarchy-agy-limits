#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/devmercenario.antigravity"
BIN_DIR="$HOME/.local/bin"
SYSTEMD_DIR="$HOME/.config/systemd/user"

echo "==> Installing devmercenario.antigravity collector plugin..."
if [[ -d "$PLUGIN_DIR/.git" ]]; then
  echo "    Already cloned at $PLUGIN_DIR (updating)..."
  git -C "$PLUGIN_DIR" pull --ff-only || true
elif [[ -d "$PLUGIN_DIR" ]]; then
  echo "    Directory already exists at $PLUGIN_DIR (skipping clone)."
else
  mkdir -p "$(dirname "$PLUGIN_DIR")"
  git clone https://github.com/devmercenario/omarchy-antigravity.git "$PLUGIN_DIR"
fi

if command -v omarchy-plugin-enable >/dev/null 2>&1; then
  omarchy-plugin-enable devmercenario.antigravity >/dev/null 2>&1 || true
fi

echo "==> Installing omarchy-agy-patch-limits to $BIN_DIR..."
mkdir -p "$BIN_DIR"
install -m 755 "$REPO_DIR/bin/omarchy-agy-patch-limits" "$BIN_DIR/omarchy-agy-patch-limits"

echo "==> Installing systemd user units to $SYSTEMD_DIR..."
mkdir -p "$SYSTEMD_DIR"
install -m 644 "$REPO_DIR/systemd/omarchy-agy-limits.path" "$SYSTEMD_DIR/omarchy-agy-limits.path"
install -m 644 "$REPO_DIR/systemd/omarchy-agy-limits.service" "$SYSTEMD_DIR/omarchy-agy-limits.service"

echo "==> Enabling omarchy-agy-limits.path..."
systemctl --user daemon-reload
systemctl --user enable --now omarchy-agy-limits.path

echo "==> Triggering initial usage refresh and limit patch..."
if command -v omarchy-agent-usage-update >/dev/null 2>&1; then
  omarchy-agent-usage-update --force agy >/dev/null 2>&1 || true
fi
"$BIN_DIR/omarchy-agy-patch-limits" || true

echo "Done! Verify with: systemctl --user status omarchy-agy-limits.path"
