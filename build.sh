#!/usr/bin/env bash
# Shortcut: ./build.sh [--release] builds tools/ateliertool and forwards to ateliertool build.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
formula --collection gt=ext/gui_toolkit/src --out build build tools/ateliertool/build.fm
exec ./build/ateliertool build "$@"
