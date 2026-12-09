#!/bin/bash
# ship-watch (el-cami0n): deploy wafb.xyz when origin/main moves.
# LaunchAgent-driven (xyz.wafb.ship, every 5 min). Builds a clean worktree
# at origin/main, syncs the vault hire copy, direct-upload deploys to Pages.
set -eu
export PATH="/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
WRANGLER=/Users/lawrence/.local/share/wafb-shipper/node_modules/.bin/wrangler
REPO=/Users/lawrence/Projects/wafb-xyz
VAULT=/Users/lawrence/Projects/blue-martian-cock
WORK=/Users/lawrence/Projects/wafb-xyz-deploy
STATE_DIR=/Users/lawrence/.local/state/wafb-xyz
STATE=$STATE_DIR/last-shipped
LOG=$STATE_DIR/ship-watch.log

log() { echo "$(date -u +%FT%TZ) $*" >> "$LOG"; }

mkdir -p "$STATE_DIR"
cd "$REPO"
git fetch origin -q
REMOTE=$(git rev-parse origin/main)
if [ -f "$STATE" ] && [ "$(cat "$STATE")" = "$REMOTE" ]; then
  exit 0
fi

log "new origin/main $REMOTE — shipping"
# Best effort: pull the vault so phone edits arrive. Uncommitted local work
# never blocks the site ship — the local vault copy is what gets synced.
git -C "$VAULT" pull --ff-only -q >> "$LOG" 2>&1 || log "vault pull skipped (local work in flight)"
if [ ! -d "$WORK" ]; then
  git worktree add --detach "$WORK" origin/main >> "$LOG" 2>&1
else
  git -C "$WORK" fetch origin -q
  git -C "$WORK" reset -q --hard origin/main
fi
cd "$WORK"
VAULT_DIR="$VAULT" ./sync-hire.sh >> "$LOG" 2>&1
npm ci --no-audit --no-fund >> "$LOG" 2>&1
npm run build >> "$LOG" 2>&1
"$WRANGLER" pages deploy dist --project-name=wafb-xyz --branch=main >> "$LOG" 2>&1
echo "$REMOTE" > "$STATE"
log "shipped $REMOTE"
