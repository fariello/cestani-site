#!/usr/bin/env bash
set -euo pipefail

VERSION=${1:-}

if [ -z "$VERSION" ]; then
  read -p "Enter release version tag (e.g. v1.0.0): " VERSION
fi

if [[ ! "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+ ]]; then
  echo "ERROR: Version must follow SemVer format vX.Y.Z (e.g. v1.0.0)"
  exit 1
fi

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_DIR="$( cd "$SCRIPT_DIR/../.." && pwd )"
RELEASES_DIR="/home/gfariello/VC/releases/site"
TARGET_DIR="${RELEASES_DIR}/${VERSION}"

echo "=== Packaging Cestani Marketing Site Release $VERSION ==="

if [ -d "$TARGET_DIR" ]; then
  echo "ERROR: Release directory $TARGET_DIR already exists!"
  exit 1
fi

# 1. Build distribution
echo "[1/3] Running build script..."
"$SCRIPT_DIR/build.sh"

# 2. Package release artifact
echo "[2/3] Staging release into $TARGET_DIR..."
mkdir -p "$TARGET_DIR"
cp -r "$REPO_DIR/dist" "$TARGET_DIR/"
cp "$REPO_DIR/README.md" "$TARGET_DIR/" 2>/dev/null || true

chmod -R 755 "$TARGET_DIR"
echo "[3/3] Release $VERSION staged successfully in $TARGET_DIR."
echo ""
echo "To deploy this release to production, run:"
echo "  $SCRIPT_DIR/deploy.sh $VERSION"
