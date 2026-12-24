#!/usr/bin/env bash
# Builds both packages into dist/. Set VERSION to override the default 0.1.0.
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
"$here/build-deb.sh" "$@"
"$here/build-appimage.sh" "$@"
