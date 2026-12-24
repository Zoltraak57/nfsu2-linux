#!/usr/bin/env bash
# Checks the packaged launcher without game assets: finds an .iso, links it into
# the XDG data folder, keeps arguments, and skips searching when the game is
# already in the data folder.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

prefix="$tmp/prefix"
mkdir -p "$prefix/usr/bin" "$prefix/usr/lib/nfsu2-linux" "$tmp/home/Downloads" "$tmp/data"
install -Dm755 "$root/packaging/nfsu2-linux-launcher.sh" "$prefix/usr/bin/nfsu2-linux"
touch "$prefix/usr/lib/nfsu2-linux/libSDL3.so.0"
cat > "$prefix/usr/lib/nfsu2-linux/underground2" <<'EOF'
#!/bin/sh
printf 'ARGS=%s\n' "$*"
printf 'LD_LIBRARY_PATH=%s\n' "${LD_LIBRARY_PATH:-}"
for iso in "$XDG_DATA_HOME/underground2/iso"/*.iso; do
    [ -e "$iso" ] && printf 'ISO_LINK=%s\n' "$iso"
done
exit 0
EOF
chmod +x "$prefix/usr/lib/nfsu2-linux/underground2"

iso="$tmp/home/Downloads/Need for Speed - Underground 2 (USA).xiso.iso"
truncate -s 101M "$iso"
(cd "$tmp" && HOME="$tmp/home" XDG_DATA_HOME="$tmp/data" USER=tester \
    "$prefix/usr/bin/nfsu2-linux" --test "two words" > "$tmp/out")
grep -qx 'ARGS=--test two words' "$tmp/out"
grep -q "^LD_LIBRARY_PATH=$prefix/usr/lib/nfsu2-linux" "$tmp/out"
link="$tmp/data/underground2/iso/$(basename "$iso")"
[ -L "$link" ]
[ "$(readlink "$link")" = "$iso" ]
grep -Fqx "ISO_LINK=$link" "$tmp/out"

# A symlinked ISO is followed and preferred over a different game's ISO.
mv "$iso" "$tmp/real.iso"
ln -s "$tmp/real.iso" "$iso"
truncate -s 101M "$tmp/home/Downloads/other.iso"
rm -rf "$tmp/data/underground2"
(cd "$tmp" && HOME="$tmp/home" XDG_DATA_HOME="$tmp/data" USER=tester \
    "$prefix/usr/bin/nfsu2-linux" > "$tmp/out_link")
link3="$tmp/data/underground2/iso/real.iso"
[ -L "$link3" ]
[ "$(readlink "$link3")" = "$tmp/real.iso" ]
[ ! -e "$tmp/data/underground2/iso/other.iso" ]
grep -Fqx "ISO_LINK=$link3" "$tmp/out_link"

# An explicit ISO path takes precedence over the search folders.
iso2="$tmp/explicit.iso"
truncate -s 101M "$iso2"
rm -rf "$tmp/data/underground2"
(cd "$tmp" && HOME="$tmp/home" XDG_DATA_HOME="$tmp/data" USER=tester NFSU2_ISO="$iso2" \
    "$prefix/usr/bin/nfsu2-linux" > "$tmp/out2")
link2="$tmp/data/underground2/iso/explicit.iso"
[ "$(readlink "$link2")" = "$iso2" ]

# Extracted game files in the data folder need no ISO search.
mkdir -p "$tmp/data/underground2/NFSUNDER"
touch "$tmp/data/underground2/default.xbe"
rm -rf "$tmp/data/underground2/iso"
(cd "$tmp" && HOME="$tmp/home" XDG_DATA_HOME="$tmp/data" USER=tester \
    "$prefix/usr/bin/nfsu2-linux" > "$tmp/out3")
[ ! -e "$tmp/data/underground2/iso" ]

echo "launcher tests passed"
