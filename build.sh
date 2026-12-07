#!/usr/bin/env bash
# Shortcut: ./build.sh [release] is ateliertool build.
# Every other step: ./build/ateliertool <command> (help lists them).
cd "$(dirname "$0")" && mkdir -p build && formula build --emit-obj --collection trame=ext/trame/src --collection vendor=ext/trame/vendor tools/ateliertool -o build/ateliertool.o && cc -no-pie build/ateliertool.o -lm -ldl -lpthread -o build/ateliertool && rm -f build/ateliertool.o && exec ./build/ateliertool build "$@"
