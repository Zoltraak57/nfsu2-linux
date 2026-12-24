#!/bin/sh
# Launcher for the packaged Linux port. The packages contain no game data: this
# looks for the user's own disc image (.iso) in common folders, links it into
# the game's XDG data folder when needed, and starts the game.
set -eu

resolve_dir() {
    target=$1
    while [ -L "$target" ]; do
        link=$(readlink "$target")
        case "$link" in
            /*) target=$link ;;
            *) target=$(dirname -- "$target")/$link ;;
        esac
    done
    CDPATH= cd -- "$(dirname -- "$target")" && pwd
}

bindir=$(resolve_dir "$0")
prefix=$(CDPATH= cd -- "$bindir/.." && pwd)
libdir="$prefix/lib/nfsu2-linux"
binary="${NFSU2_BINARY:-$libdir/underground2}"
if [ ! -x "$binary" ]; then
    binary=/usr/lib/nfsu2-linux/underground2
fi

if [ -e "$libdir/libSDL3.so.0" ]; then
    LD_LIBRARY_PATH="$libdir${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export LD_LIBRARY_PATH
fi

home=${HOME:-/tmp}
case "${XDG_DATA_HOME:-}" in
    /*) data_base=$XDG_DATA_HOME ;;
    *) data_base=$home/.local/share ;;
esac
data="$data_base/underground2"
user=${USER:-$(id -un 2>/dev/null || printf '%s' user)}

has_game() {
    if [ -f "$data/default.xbe" ] &&
        find "$data" -maxdepth 1 -type d -iname 'nfsunder*' -print -quit 2>/dev/null | grep -q .; then
        return 0
    fi
    for dir in "$data" "$data/iso" "$data/assets"; do
        [ -d "$dir" ] || continue
        for iso in "$dir"/*.iso "$dir"/*.ISO "$dir"/*.Iso "$dir"/*.iSo; do
            [ -f "$iso" ] && return 0
        done
    done
    return 1
}

find_isos() {
    find "$1" -maxdepth 2 \( -type f -o -type l \) \( -iname '*.iso' -o -iname '*.xiso' \) -print 2>/dev/null |
        while IFS= read -r f; do
            [ -f "$f" ] || continue
            size=$(stat -Lc %s -- "$f" 2>/dev/null || printf 0)
            if [ "$size" -ge 104857600 ]; then
                printf '%s\n' "$f"
            fi
        done
}

find_iso() {
    if [ -n "${NFSU2_ISO:-}" ] && [ -f "$NFSU2_ISO" ]; then
        printf '%s\n' "$NFSU2_ISO"
        return 0
    fi
    for pass in underground any; do
        for dir in \
            ${NFSU2_APPIMAGE_DIR:+"$NFSU2_APPIMAGE_DIR"} \
            "$PWD" \
            "$home/Downloads" "$home/Downloads/iso" \
            "$home/Games" "$home/games" "$home/iso" \
            "$home/Desktop" "$home/Documents" "$home" \
            /media/"$user"/* /run/media/"$user"/* /mnt/*; do
            [ -n "$dir" ] && [ -d "$dir" ] || continue
            if [ "$pass" = underground ]; then
                found=$(find_isos "$dir" |
                    sort | awk 'tolower($0) ~ /underground/ { print; exit }')
            else
                found=$(find_isos "$dir" | sort | head -n 1)
            fi
            if [ -n "$found" ]; then
                printf '%s\n' "$found"
                return 0
            fi
        done
    done
    return 0
}

if ! has_game; then
    iso=$(find_iso)
    if [ -n "$iso" ]; then
        iso=$(readlink -f "$iso" 2>/dev/null || printf '%s' "$iso")
        if mkdir -p "$data/iso" 2>/dev/null; then
            target="$data/iso/$(basename -- "$iso")"
            if [ -L "$target" ] || [ ! -e "$target" ]; then
                ln -sfn -- "$iso" "$target" 2>/dev/null || true
            fi
        fi
    fi
fi

if [ ! -x "$binary" ]; then
    printf 'nfsu2-linux: game executable not found: %s\n' "$binary" >&2
    exit 1
fi
exec "$binary" "$@"
