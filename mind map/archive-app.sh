#!/bin/zsh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

./build-app.sh

mkdir -p dist
ARCHIVE_PATH="dist/MindMap-Glass-macOS.zip"
rm -f "$ARCHIVE_PATH"

ditto -c -k --sequesterRsrc --keepParent "dist/MindMap Glass.app" "$ARCHIVE_PATH"

echo "Created: $ARCHIVE_PATH"
