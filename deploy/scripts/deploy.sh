#!/usr/bin/env bash
set -euo pipefail

VERSION=${1:-}

if [ -z "$VERSION" ]; then
  read -p "Enter release version to deploy (e.g. v1.0.0): " VERSION
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
RELEASES_DIR="/home/gfariello/VC/releases/site"
TARGET_DIR="${RELEASES_DIR}/${VERSION}"
CURRENT_LINK="${RELEASES_DIR}/current"
PREVIOUS_LINK="${RELEASES_DIR}/previous"

if [ ! -d "$TARGET_DIR" ]; then
  echo "Release $TARGET_DIR not found. Packaging release now..."
  "$SCRIPT_DIR/release.sh" "$VERSION"
fi

echo "=== Deploying Cestani Marketing Site $VERSION to Production ==="

# Save previous release link for instant rollback
if [ -L "$CURRENT_LINK" ]; then
  OLD_TARGET=$(readlink -f "$CURRENT_LINK" || true)
  if [ -n "$OLD_TARGET" ] && [ -d "$OLD_TARGET" ]; then
    ln -sfn "$OLD_TARGET" "$PREVIOUS_LINK"
    echo "[1/3] Recorded previous release: $OLD_TARGET -> $PREVIOUS_LINK"
  fi
fi

# Atomic symlink flip
echo "[2/3] Flipping production symlink to $VERSION..."
mkdir -p "$RELEASES_DIR"
ln -sfn "$TARGET_DIR" "$CURRENT_LINK"
chmod -R 755 "$RELEASES_DIR"

# Reload Nginx
echo "[3/3] Testing and reloading Nginx..."
if command -v nginx &>/dev/null; then
  sudo nginx -t && sudo systemctl reload nginx || true
fi

echo "=== DEPLOYMENT SUCCESSFUL! ==="
echo "Version $VERSION is now active on production (www.cestani.com / cestani.com)!"
echo "Active Symlink: $CURRENT_LINK -> $TARGET_DIR"
