#!/usr/bin/env bash
# calm-pi bootstrap — idempotent, project-local install
# Run once after cloning: bash install.sh
set -euo pipefail

# Require pi
if ! command -v pi >/dev/null 2>&1; then
  echo "pi not found. Install it first:"
  echo "  npm i -g @mariozechner/pi-coding-agent"
  exit 1
fi

# Require jq for settings.json parsing
if ! command -v jq >/dev/null 2>&1; then
  echo "jq not found. Install it first (e.g. apt install jq / brew install jq)"
  exit 1
fi

SETTINGS=".pi/settings.json"

if [[ ! -f "$SETTINGS" ]]; then
  echo "Error: $SETTINGS not found. Run from the calm-pi root."
  exit 1
fi

echo "Installing calm-pi packages (project-local)..."
echo ""

while IFS= read -r pkg; do
  echo "  pi install -l \"$pkg\""
  pi install -l "$pkg"
done < <(jq -r '.packages[]' "$SETTINGS")

echo ""
echo "Done. All packages installed at project scope."
echo ""
echo "One-time per-user steps (not automated):"
echo "  1. Set caveman default: run pi, then /caveman config → set defaultLevel to lite"
echo "  2. Set pi-memory-md repo: add to ~/.pi/agent/settings.json:"
echo '     { "pi-memory-md": { "memoryDir": { "repoUrl": "git@github.com:you/memory.git" } } }'
echo "  3. pi-vcc override (optional): edit ~/.pi/agent/pi-vcc-config.json"
echo '     { "overrideDefaultCompaction": true }'
echo ""
echo "Run: pi"
