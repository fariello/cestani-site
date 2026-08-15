#!/usr/bin/env bash
set -euo pipefail

RELEASES_DIR="/home/gfariello/VC/releases/site"
CURRENT_LINK="${RELEASES_DIR}/current"
PREVIOUS_LINK="${RELEASES_DIR}/previous"

echo "=== Cestani Marketing Site Rollback Manager ==="

if [ ! -d "$RELEASES_DIR" ]; then
  echo "ERROR: Releases directory $RELEASES_DIR does not exist!"
  exit 1
fi

CURRENT=$(readlink -f "$CURRENT_LINK" 2>/dev/null || echo "None")
PREVIOUS=$(readlink -f "$PREVIOUS_LINK" 2>/dev/null || echo "None")

echo "Currently Active: $CURRENT"
echo "Previous Release: $PREVIOUS"
echo ""
echo "Available Releases:"
ls -l "$RELEASES_DIR" | grep '^d' | awk '{print $9}' || true
echo ""

TARGET_VERSION=${1:-}
if [ -z "$TARGET_VERSION" ]; then
  if [ "$PREVIOUS" != "None" ]; then
    DEFAULT_VER=$(basename "$PREVIOUS")
    read -p "Enter version tag to roll back to [default: $DEFAULT_VER]: " TARGET_VERSION
    TARGET_VERSION=${TARGET_VERSION:-$DEFAULT_VER}
  else
    read -p "Enter version tag to roll back to (e.g. v1.0.0): " TARGET_VERSION
  fi
fi

TARGET_DIR="${RELEASES_DIR}/${TARGET_VERSION}"
if [ ! -d "$TARGET_DIR" ]; then
  echo "ERROR: Version directory $TARGET_DIR does not exist!"
  exit 1
fi

echo "Flipping production symlink to $TARGET_VERSION..."
ln -sfn "$TARGET_DIR" "$CURRENT_LINK"

echo "Reloading Nginx..."
if command -v nginx &>/dev/null; then
  sudo nginx -t && sudo systemctl reload nginx || true
fi

echo "SUCCESS: Production rolled back to $TARGET_VERSION!"
