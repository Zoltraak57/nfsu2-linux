#!/usr/bin/env bash
# Linux host unit and integration checks. No game assets are needed.
set -euo pipefail
cd "$(dirname "$0")/.."

CXX=${CXX:-clang++}
BUILD=${TMPDIR:-/tmp}/nfsu2-linux-tests
mkdir -p "$BUILD"

"$CXX" -std=c++20 -Wall -Wextra -Werror -I native -I src tests/linux_test.cpp -o "$BUILD/linux_test"
"$BUILD/linux_test"

"$CXX" -std=c++20 -Wall -Wextra -Werror -D__ANDROID__ -I native -I src tests/linux_test.cpp -o "$BUILD/android_constants_test"
"$BUILD/android_constants_test"

tests/launcher_test.sh
