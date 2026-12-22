# omarchy-agy-limits

Fixes missing/zeroed Gemini quota limits in Omarchy's built-in **Agents** (`omarchy.agents`) bar widget without modifying `/usr/share/omarchy/`.

## How it works

1. Clones [`devmercenario/omarchy-antigravity`](https://github.com/devmercenario/omarchy-antigravity) into `~/.config/omarchy/plugins/devmercenario.antigravity` so its collector (`omarchy-agent-usage-antigravity`, which falls back to `agy -p /usage`) is available.
2. Installs `~/.local/bin/omarchy-agy-patch-limits`, which watches for missing Gemini limits in `~/.local/state/omarchy/agents/usage/agy.json` and atomically patches the `limits` array in Omarchy's native format.
3. Enables a systemd user path unit (`omarchy-agy-limits.path` -> `omarchy-agy-limits.service`) that runs the patcher automatically whenever `agy.json` changes.

## Prerequisites

- Omarchy Linux (4.5+ / 4.6+)
- Google Antigravity CLI (`agy`) installed and signed in
- `python3`, `git`, and `libsecret` (`secret-tool`)

## Install

```bash
git clone https://github.com/Jodarini/omarchy-agy-limits.git
cd omarchy-agy-limits
./install.sh
```

## Verify

```bash
systemctl --user status omarchy-agy-limits.path
cat ~/.local/state/omarchy/agents/usage/agy.json | jq .limits
```

## Uninstall

```bash
./uninstall.sh
```
