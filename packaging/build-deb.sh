#!/usr/bin/env bash
# Builds a .deb containing the port, its launcher and a private SDL3 copy, but no
# game files or disc image. Run ./build.sh first.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

version=${VERSION:-0.1.0}
bin=${NFSU2_BIN:-out/build/linux/underground2}
if [ ! -x "$bin" ]; then
    echo "Missing $bin; run ./build.sh first." >&2
    exit 1
fi
sdl=$(ldd "$bin" | awk '/libSDL3\.so/ { for (i = 1; i <= NF; i++) if ($i ~ /^\/.*libSDL3\.so/) { print $i; exit } }')
if [ -z "$sdl" ] || [ ! -e "$sdl" ]; then
    echo "Could not find libSDL3.so.0 linked by $bin." >&2
    exit 1
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/nfsu2-deb.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
stage="$tmp/nfsu2-linux_${version}_amd64"
mkdir -p "$stage/DEBIAN" \
    "$stage/usr/bin" \
    "$stage/usr/lib/nfsu2-linux" \
    "$stage/usr/share/applications" \
    "$stage/usr/share/icons/hicolor/256x256/apps" \
    "$stage/usr/share/doc/nfsu2-linux" \
    "$stage/usr/share/licenses/nfsu2-linux"

install -Dm755 "$bin" "$stage/usr/lib/nfsu2-linux/underground2"
install -Dm755 packaging/nfsu2-linux-launcher.sh "$stage/usr/bin/nfsu2-linux"
install -Dm644 "$sdl" "$stage/usr/lib/nfsu2-linux/libSDL3.so.0"
install -Dm644 packaging/nfsu2-linux.desktop "$stage/usr/share/applications/nfsu2-linux.desktop"
install -Dm644 packaging/nfsu2-linux.png "$stage/usr/share/icons/hicolor/256x256/apps/nfsu2-linux.png"
install -Dm644 LICENSE "$stage/usr/share/licenses/nfsu2-linux/LICENSE"
install -Dm644 README.md "$stage/usr/share/doc/nfsu2-linux/README.md"
for license in /usr/share/licenses/SDL3/LICENSE.txt /usr/share/doc/libsdl3-dev/copyright; do
    if [ -f "$license" ]; then
        install -Dm644 "$license" "$stage/usr/share/doc/nfsu2-linux/SDL3-LICENSE.txt"
        break
    fi
done

if find "$stage" -type f \( -iname '*.iso' -o -iname '*.xiso' -o -iname 'default.xbe' \) -print -quit | grep -q .; then
    echo "Refusing to package game data in $stage." >&2
    exit 1
fi

installed_kb=$(du -sk "$stage/usr" | awk '{ print $1 }')
cat > "$stage/DEBIAN/control" <<EOF
Package: nfsu2-linux
Version: $version
Section: games
Priority: optional
Architecture: amd64
Maintainer: Zoltraak57 <Zoltraak57@users.noreply.github.com>
Installed-Size: $installed_kb
Depends: libc6, libstdc++6, libgcc-s1, libvulkan1
Homepage: https://github.com/Zoltraak57/nfsu2-linux
Description: unofficial native Linux x86-64 port of Need for Speed: Underground 2 (Xbox)
 Native port built from the Xbox USA disc with XboxXBE-Recomp, using Vulkan
 and SDL3. This package contains no game data or disc image. Put your own
 default.xbe and NFSUNDER folder from the USA disc in
 ~/.local/share/underground2, or choose the disc's .iso/.xiso in the
 launcher's file picker on first start.
EOF

mkdir -p dist
output="dist/nfsu2-linux_${version}_amd64.deb"
dpkg-deb --root-owner-group --build "$stage" "$output" >/dev/null
echo "Built $output"
