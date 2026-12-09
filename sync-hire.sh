#!/bin/sh
# sync-hire.sh — vault -> site. Copies the hire-page source of truth
# (edited from the phone in Obsidian) into the site before building.
# Usage: ./sync-hire.sh && npm run build
set -eu
SRC="${VAULT_DIR:-/home/jd/Projects/blue-martian-cock}/writing/pages/hire.md"
DEST="$(dirname "$0")/src/hire-body.md"
cp "$SRC" "$DEST"
echo "sync: hire.md -> src/hire-body.md"
