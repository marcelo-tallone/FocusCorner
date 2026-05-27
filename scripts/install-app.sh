#!/bin/sh
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="FocusCorner.app"
SOURCE_APP="$ROOT_DIR/.build/$APP_NAME"
TARGET_APP="/Applications/$APP_NAME"

sh "$ROOT_DIR/scripts/build-app.sh"

pkill -x FocusCorner 2>/dev/null || true
sleep 0.5

if [ -d "$TARGET_APP" ]; then
    rm -rf "$TARGET_APP"
fi

cp -R "$SOURCE_APP" "$TARGET_APP"
sleep 0.5
open "$TARGET_APP"

echo "Installed $TARGET_APP"
