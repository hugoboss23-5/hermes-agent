#!/usr/bin/env bash
# One-shot Hermes install for Hugo's WSL Ubuntu-22.04.
# Resume path after the 2026-05-02 session got stuck on PowerShell line-wrap
# breaking &&-chained commands. This script is one bash token, no chains
# at the PS prompt, so wrapping is harmless.
#
# Run from PowerShell:
#   wsl -d Ubuntu-22.04 -- bash ~/hermes-fork/scripts/hugo-install-wsl.sh

set -euo pipefail

REPO="$HOME/hermes-fork"
BRANCH="rango-critic-skill"

echo "[1/6] cd $REPO and check out $BRANCH"
cd "$REPO"
git fetch origin
git checkout "$BRANCH"
git pull --ff-only origin "$BRANCH"

echo "[2/6] remove old Node 12 dev packages that block the upgrade"
sudo apt-get remove -y libnode-dev libnode72 || true

echo "[3/6] install Node 20 from nodesource"
if ! curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -; then
  echo "nodesource setup failed — already configured? continuing"
fi
sudo apt-get install -y nodejs
node --version

echo "[4/6] install Claude Code CLI globally"
sudo npm install -g @anthropic-ai/claude-code
claude --version || true

echo "[5/6] run claude setup-token (browser will open — paste sk-ant-oat-... back)"
claude setup-token

echo "[6/6] run Hermes installer"
bash "$REPO/scripts/install.sh"

echo
echo "DONE. Next: run 'hermes setup' (pick Quick), choose Anthropic, option 1 (Claude Pro/Max OAuth)."
echo "The rango-critic skill is pre-loaded at $REPO/skills/rango/critic/SKILL.md"
