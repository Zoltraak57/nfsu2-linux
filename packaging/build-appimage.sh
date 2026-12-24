#!/usr/bin/env bash
# Builds an AppImage containing the port, its launcher and a private SDL3 copy,
# but no game files or disc image. Run ./build.sh first.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

version=${VERSION:-0.1.0}
bin=${NFSU2_BIN:-out/build/linux/underground2}
if [ ! -x "$bin" ]; then
    echo "Missing $bin; run ./build.sh first." >&2
    exit 1
fi
if ! command -v appimagetool >/dev/null; then
    echo "Missing appimagetool." >&2
    exit 1
fi
sdl=$(ldd "$bin" | awk '/libSDL3\.so/ { for (i = 1; i <= NF; i++) if ($i ~ /^\/.*libSDL3\.so/) { print $i; exit } }')
if [ -z "$sdl" ] || [ ! -e "$sdl" ]; then
    echo "Could not find libSDL3.so.0 linked by $bin." >&2
    exit 1
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/nfsu2-appimage.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
appdir="$tmp/nfsu2-linux.AppDir"
mkdir -p "$appdir/usr/bin" \
    "$appdir/usr/lib/nfsu2-linux" \
    "$appdir/usr/share/applications" \
    "$appdir/usr/share/icons/hicolor/256x256/apps" \
    "$appdir/usr/share/doc/nfsu2-linux" \
    "$appdir/usr/share/licenses/nfsu2-linux"

install -Dm755 "$bin" "$appdir/usr/lib/nfsu2-linux/underground2"
install -Dm755 packaging/nfsu2-linux-launcher.sh "$appdir/usr/bin/nfsu2-linux"
install -Dm644 "$sdl" "$appdir/usr/lib/nfsu2-linux/libSDL3.so.0"
install -Dm755 packaging/AppRun "$appdir/AppRun"
install -Dm644 packaging/nfsu2-linux.desktop "$appdir/nfsu2-linux.desktop"
install -Dm644 packaging/nfsu2-linux.png "$appdir/nfsu2-linux.png"
install -Dm644 packaging/nfsu2-linux.desktop "$appdir/usr/share/applications/nfsu2-linux.desktop"
install -Dm644 packaging/nfsu2-linux.png "$appdir/usr/share/icons/hicolor/256x256/apps/nfsu2-linux.png"
install -Dm644 LICENSE "$appdir/usr/share/licenses/nfsu2-linux/LICENSE"
install -Dm644 README.md "$appdir/usr/share/doc/nfsu2-linux/README.md"
for license in /usr/share/licenses/SDL3/LICENSE.txt /usr/share/doc/libsdl3-dev/copyright; do
    if [ -f "$license" ]; then
        install -Dm644 "$license" "$appdir/usr/share/doc/nfsu2-linux/SDL3-LICENSE.txt"
        break
    fi
done

if find "$appdir" -type f \( -iname '*.iso' -o -iname '*.xiso' -o -iname 'default.xbe' \) -print -quit | grep -q .; then
    echo "Refusing to package game data in $appdir." >&2
    exit 1
fi

mkdir -p dist
output="dist/nfsu2-linux-${version}-x86_64.AppImage"
rm -f "$output"
ARCH=x86_64 appimagetool --no-appstream "$appdir" "$output"
echo "Built $output"
