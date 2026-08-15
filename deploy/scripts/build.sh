#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_DIR="$( cd "$SCRIPT_DIR/../.." && pwd )"
DIST_DIR="$REPO_DIR/dist"

echo "==> Building Cestani Marketing Site..."
rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR/assets" "$DIST_DIR/css" "$DIST_DIR/js"

# Copy source assets
cp -r "$REPO_DIR/src/assets/"* "$DIST_DIR/assets/"
cp -r "$REPO_DIR/src/css/"* "$DIST_DIR/css/"
cp -r "$REPO_DIR/src/js/"* "$DIST_DIR/js/"
# Copy all top-level HTML pages from src/
for html in "$REPO_DIR/src/"*.html; do
  [ -e "$html" ] || continue
  cp "$html" "$DIST_DIR/$(basename "$html")"
done

# Copy public static files
if [ -d "$REPO_DIR/public" ]; then
  cp -r "$REPO_DIR/public/"* "$DIST_DIR/" || true
fi

chmod -R 755 "$DIST_DIR"
echo "==> Build completed successfully into $DIST_DIR"
