#!/usr/bin/env bash
# Humo English — Sync Script (Linux bash)
# Commits and pushes changes to GitHub. Refuses to run without internet.
# Usage: ./sync.sh "commit message"

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

MSG="${1:-sync: work in progress}"

# Check internet connectivity to github.com
if ! curl -sSf --max-time 5 https://github.com >/dev/null 2>&1; then
  echo "[ERROR] No internet connection (cannot reach github.com). Refusing to sync."
  echo "        Your changes are saved locally on the flash drive, but NOT backed up to GitHub."
  exit 1
fi

if ! git remote get-url origin >/dev/null 2>&1; then
  echo "[ERROR] No 'origin' remote configured. Add it first:"
  echo "        git remote add origin https://github.com/<USER>/<REPO>.git"
  exit 1
fi

if [ -n "$(git status --porcelain)" ]; then
  git add -A
  git commit -m "$MSG"
else
  echo "[INFO] Working tree clean, checking for unpushed commits..."
fi

UNPUSHED=$(git log --branches --not --remotes --oneline 2>/dev/null || true)
if [ -n "$UNPUSHED" ]; then
  echo "[INFO] Pushing commits to origin..."
  git push
  echo "[OK] Synced with GitHub!"
else
  echo "[OK] Everything is already up to date with GitHub."
fi
