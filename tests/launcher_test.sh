#!/usr/bin/env bash
# Checks the packaged launcher without game assets: it asks for an ISO instead
# of selecting another game's ISO, links the chosen file under the canonical
# name, keeps arguments, and skips the picker when the game is already present.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

prefix="$tmp/prefix"
mkdir -p "$prefix/usr/bin" "$prefix/usr/lib/nfsu2-linux" "$tmp/home/Downloads" "$tmp/data" "$tmp/bin" "$tmp/cwd"
install -Dm755 "$root/packaging/nfsu2-linux-launcher.sh" "$prefix/usr/bin/nfsu2-linux"
touch "$prefix/usr/lib/nfsu2-linux/libSDL3.so.0"
cat > "$prefix/usr/lib/nfsu2-linux/underground2" <<'EOF'
#!/bin/sh
printf 'RAN=1\n'
printf 'ARGS=%s\n' "$*"
printf 'LD_LIBRARY_PATH=%s\n' "${LD_LIBRARY_PATH:-}"
for iso in "$XDG_DATA_HOME/underground2/iso"/*.iso; do
    [ -L "$iso" ] || [ -e "$iso" ] || continue
    printf 'ISO_LINK=%s\n' "$iso"
    if [ -L "$iso" ]; then
        printf 'ISO_TARGET=%s\n' "$(readlink "$iso")"
    fi
done
exit 0
EOF
chmod +x "$prefix/usr/lib/nfsu2-linux/underground2"
cat > "$tmp/bin/zenity" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$FAKE_ZENITY_LOG"
if [ -n "${FAKE_ZENITY_PICK:-}" ]; then
    printf '%s\n' "$FAKE_ZENITY_PICK"
    exit 0
fi
exit 1
EOF
chmod +x "$tmp/bin/zenity"
canonical="$tmp/data/underground2/iso/Need for Speed - Underground 2 (USA).iso"
run_launcher() {
    (cd "$tmp/cwd" && HOME="$tmp/home" XDG_DATA_HOME="$tmp/data" "$@")
}

iso="$tmp/home/Downloads/Need for Speed - Underground 2 (USA).xiso.iso"
truncate -s 101M "$iso"

# Explicit NFSU2_ISO avoids the picker and links under the canonical name.
run_launcher env NFSU2_ISO="$iso" NFSU2_NO_GUI=1 \
    "$prefix/usr/bin/nfsu2-linux" --test "two words" > "$tmp/out"
grep -qx 'RAN=1' "$tmp/out"
grep -qx 'ARGS=--test two words' "$tmp/out"
grep -q "^LD_LIBRARY_PATH=$prefix/usr/lib/nfsu2-linux" "$tmp/out"
[ -L "$canonical" ]
[ "$(readlink "$canonical")" = "$iso" ]
grep -Fqx "ISO_LINK=$canonical" "$tmp/out"
grep -Fqx "ISO_TARGET=$iso" "$tmp/out"

# The canonical link makes the next launch skip the picker.
run_launcher env NFSU2_NO_GUI=1 "$prefix/usr/bin/nfsu2-linux" > "$tmp/out_again"
grep -qx 'RAN=1' "$tmp/out_again"

# Another game's ISO is not selected automatically; the picker is used and
# its choice wins. A .xiso file is linked with the .iso extension the game reads.
other="$tmp/home/Downloads/Need for Speed - Most Wanted - Black Edition (USA).xiso.iso"
truncate -s 101M "$other"
picked_dir="$tmp/picked"
mkdir -p "$picked_dir"
picked="$picked_dir/My Underground 2 Copy.xiso"
truncate -s 101M "$picked"
rm -rf "$tmp/data/underground2"
: > "$tmp/zenity.log"
run_launcher env PATH="$tmp/bin:$PATH" DISPLAY=:test FAKE_ZENITY_LOG="$tmp/zenity.log" \
    FAKE_ZENITY_PICK="$picked" "$prefix/usr/bin/nfsu2-linux" > "$tmp/out_gui"
grep -q -- '--file-selection' "$tmp/zenity.log"
grep -qx 'RAN=1' "$tmp/out_gui"
[ -L "$canonical" ]
[ "$(readlink "$canonical")" = "$picked" ]
grep -Fqx "ISO_LINK=$canonical" "$tmp/out_gui"
grep -Fqx "ISO_TARGET=$picked" "$tmp/out_gui"

# Cancelling the GUI picker does not launch the game or link anything.
rm -rf "$tmp/data/underground2"
: > "$tmp/zenity.log"
if run_launcher env PATH="$tmp/bin:$PATH" DISPLAY=:test FAKE_ZENITY_LOG="$tmp/zenity.log" \
    FAKE_ZENITY_PICK= "$prefix/usr/bin/nfsu2-linux" > "$tmp/out_cancel" 2>&1; then
    echo "launcher should fail when the picker is cancelled" >&2
    exit 1
fi
! grep -q '^RAN=1' "$tmp/out_cancel"
[ ! -e "$tmp/data/underground2/iso" ]

# The old launcher's auto-linked other game is ignored, even under the
# canonical name; with no picker input the launcher stops instead of starting
# the wrong game.
mkdir -p "$tmp/data/underground2/iso"
ln -s "$other" "$tmp/data/underground2/iso/Need for Speed - Most Wanted - Black Edition (USA).xiso.iso"
ln -s "$other" "$canonical"
if run_launcher env NFSU2_NO_GUI=1 "$prefix/usr/bin/nfsu2-linux" < /dev/null > "$tmp/out_old" 2>&1; then
    echo "launcher should not accept another game's symlink as the game" >&2
    exit 1
fi
! grep -q '^RAN=1' "$tmp/out_old"

# Terminal picker: retry after a bad path, then accept a valid .xiso and link it.
rm -rf "$tmp/data/underground2"
printf '%s\n%s\n%s\n' "$tmp/missing.iso" "$picked" "" |
    run_launcher env NFSU2_NO_GUI=1 "$prefix/usr/bin/nfsu2-linux" > "$tmp/out_term" 2> "$tmp/err_term"
grep -qx 'RAN=1' "$tmp/out_term"
grep -q 'not a .iso/.xiso' "$tmp/err_term"
[ -L "$canonical" ]
[ "$(readlink "$canonical")" = "$picked" ]

# Extracted game files in the data folder need no ISO picker.
rm -rf "$tmp/data/underground2"
mkdir -p "$tmp/data/underground2/NFSUNDER"
touch "$tmp/data/underground2/default.xbe"
run_launcher env NFSU2_NO_GUI=1 "$prefix/usr/bin/nfsu2-linux" < /dev/null > "$tmp/out_files"
grep -qx 'RAN=1' "$tmp/out_files"
[ ! -e "$tmp/data/underground2/iso" ]

# An invalid explicit path is rejected.
if run_launcher env NFSU2_ISO="$tmp/missing.iso" NFSU2_NO_GUI=1 \
    "$prefix/usr/bin/nfsu2-linux" < /dev/null > "$tmp/out_bad" 2>&1; then
    echo "launcher should reject an invalid NFSU2_ISO" >&2
    exit 1
fi
grep -q 'NFSU2_ISO is not' "$tmp/out_bad"

echo "launcher tests passed"
