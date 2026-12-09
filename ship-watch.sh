#!/bin/bash
# ship-watch: deploy wafb.xyz when origin/main moves.
# Timer-driven (wafb-ship.timer). Builds a clean worktree at origin/main,
# syncs the vault hire copy, and direct-upload deploys to Pages production.
set -eu
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
REPO=/home/jd/Projects/wafb-xyz
WORK=/home/jd/Projects/wafb-xyz-deploy
STATE_DIR=/home/jd/.local/state/wafb-xyz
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
if [ ! -d "$WORK" ]; then
  git worktree add --detach "$WORK" origin/main >> "$LOG" 2>&1
else
  git -C "$WORK" fetch origin -q
  git -C "$WORK" reset -q --hard origin/main
fi
cd "$WORK"
VAULT_DIR="${VAULT_DIR:-/home/jd/Projects/blue-martian-cock}" ./sync-hire.sh >> "$LOG" 2>&1
/usr/sbin/mise x node@24 -- npm ci --no-audit --no-fund >> "$LOG" 2>&1
/usr/sbin/mise x node@24 -- npm run build >> "$LOG" 2>&1
/usr/sbin/mise x wrangler@latest -- wrangler pages deploy dist --project-name=wafb-xyz --branch=main >> "$LOG" 2>&1
echo "$REMOTE" > "$STATE"
log "shipped $REMOTE"
