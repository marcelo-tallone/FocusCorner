#!/bin/sh
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

sh "$ROOT_DIR/scripts/build-app.sh"
open "$ROOT_DIR/.build/FocusCorner.app"
