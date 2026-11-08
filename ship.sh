#!/usr/bin/env bash
# Ship wafb.xyz edits to the live site. One command, no questions.
# Model: get-lean's ship.sh. Sync vault essays, verify the Astro build,
# commit, push; Cloudflare Pages builds `dist` off main.
set -e
cd /home/jd/Projects/wafb-xyz
export VAULT_DIR="${VAULT_DIR:-/home/jd/Projects/blue-martian-cock/writing/essays}"
./sync-essays.sh
npm run build
git add -A
if git diff --cached --quiet; then
  echo "nothing new — live site already matches."
else
  git -c commit.gpgsign=false -c user.name="JD Lewin" -c user.email="aloha@jdlew.in" \
    commit -q -m "Ship $(date +%F-%H%M)"
  git push origin main 2>&1 | tail -n 1
  echo "shipped — Cloudflare Pages builds dist, live in a minute or two."
fi
