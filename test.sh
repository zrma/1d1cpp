#!/bin/sh
set -eu

BUILD_DIR="${BUILD_DIR:-cmake-build-local}"
CMAKE_BUILD_TYPE="${CMAKE_BUILD_TYPE:-Debug}"
ENABLE_COVERAGE="${ENABLE_COVERAGE:-OFF}"

cmake --version

if [ -n "${CMAKE_GENERATOR:-}" ]; then
    cmake -S . -B "$BUILD_DIR" -G "$CMAKE_GENERATOR" \
        -DCMAKE_BUILD_TYPE="$CMAKE_BUILD_TYPE" \
        -DENABLE_COVERAGE="$ENABLE_COVERAGE"
else
    cmake -S . -B "$BUILD_DIR" \
        -DCMAKE_BUILD_TYPE="$CMAKE_BUILD_TYPE" \
        -DENABLE_COVERAGE="$ENABLE_COVERAGE"
fi

cmake --build "$BUILD_DIR" --target Google_Tests_run --parallel
ctest --test-dir "$BUILD_DIR" --output-on-failure

if command -v valgrind >/dev/null 2>&1; then
    exec ./scripts/valgrind.sh "$BUILD_DIR/test/Google_Tests_run"
elif [ "${REQUIRE_VALGRIND:-OFF}" = ON ]; then
    echo "valgrind is required but not installed" >&2
    exit 1
else
    echo "valgrind not found; skipping leak check"
fi
