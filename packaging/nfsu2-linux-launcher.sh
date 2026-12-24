#!/bin/sh
# Launcher for the packaged Linux port. The packages contain no game data: on
# first start this asks the player to choose their own USA disc image (.iso or
# .xiso) and links it into the game's XDG data folder. It never selects ISO
# files from other games automatically.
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
iso_dir="$data/iso"
canonical="$iso_dir/Need for Speed - Underground 2 (USA).iso"
marker="$iso_dir/.selected-iso"

has_game() {
    if [ -f "$data/default.xbe" ] &&
        find "$data" -maxdepth 1 -type d -iname 'nfsunder*' -print -quit 2>/dev/null | grep -q .; then
        return 0
    fi
    # Only trust the disc image the player selected with this launcher. A link
    # left by the old auto-detecting launcher may point at another game's ISO.
    if [ -L "$canonical" ] && [ -f "$marker" ]; then
        selected=$(cat "$marker" 2>/dev/null || true)
        current=$(readlink -f "$canonical" 2>/dev/null || true)
        if [ -n "$selected" ] && [ "$selected" = "$current" ] && valid_iso "$current"; then
            return 0
        fi
    fi
    return 1
}

valid_iso() {
    [ -n "${1:-}" ] && [ -f "$1" ] || return 1
    case "$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')" in
        *.iso|*.xiso) ;;
        *) return 1 ;;
    esac
    size=$(stat -Lc %s -- "$1" 2>/dev/null || printf 0)
    [ "$size" -ge 104857600 ]
}

gui_available() {
    [ "${NFSU2_NO_GUI:-0}" != 1 ] && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]
}

has_zenity() { command -v zenity >/dev/null 2>&1; }
has_kdialog() { command -v kdialog >/dev/null 2>&1; }

gui_error() {
    if has_zenity; then
        zenity --error --title="Need for Speed: Underground 2" --text="$1" >/dev/null 2>&1 || true
    elif has_kdialog; then
        kdialog --title "Need for Speed: Underground 2" --error "$1" >/dev/null 2>&1 || true
    fi
}

fail() {
    printf 'nfsu2-linux: %s\n' "$1" >&2
    if gui_available && { has_zenity || has_kdialog; } && [ ! -t 2 ]; then
        gui_error "$1"
    fi
    exit 1
}

pick_start() {
    for dir in "$home/Downloads" "$home/Games" "$home/Desktop" "$PWD" "$home"; do
        if [ -d "$dir" ]; then
            printf '%s\n' "$dir"
            return 0
        fi
    done
    printf '%s\n' "$home"
}

pick_iso_gui() {
    start=$1
    if has_zenity; then
        zenity --file-selection \
            --title="Select your Need for Speed: Underground 2 disc image" \
            --filename="$start/" \
            --file-filter="Disc images (*.iso, *.xiso) | *.iso *.ISO *.Iso *.iSo *.xiso *.XISO *.Xiso *.xiso.iso" \
            --file-filter="All files | *" 2>/dev/null
    elif has_kdialog; then
        kdialog --title "Select your Need for Speed: Underground 2 disc image" \
            --getopenfilename "$start/" "Disc images (*.iso *.ISO *.xiso *.XISO *.xiso.iso)|All files (*)" 2>/dev/null
    else
        return 127
    fi
}

pick_iso_terminal() {
    printf 'Select your Need for Speed: Underground 2 disc image (.iso or .xiso).\n' >&2
    printf 'Path (leave empty to cancel): ' >&2
    picked=
    IFS= read -r picked || return 1
    [ -n "$picked" ] || return 1
    case "$picked" in
        \"*\") picked=${picked#\"}; picked=${picked%\"} ;;
        \'*\') picked=${picked#\'}; picked=${picked%\'} ;;
    esac
    case "$picked" in
        "~") picked=$home ;;
        "~"/*) picked=$home/${picked#"~"/} ;;
    esac
    printf '%s\n' "$picked"
}

select_iso() {
    if [ -n "${NFSU2_ISO:-}" ]; then
        if valid_iso "$NFSU2_ISO"; then
            printf '%s\n' "$NFSU2_ISO"
            return 0
        fi
        fail "NFSU2_ISO is not a .iso/.xiso file of at least 100 MB: $NFSU2_ISO"
    fi
    start=$(pick_start)
    if gui_available && { has_zenity || has_kdialog; }; then
        while :; do
            if picked=$(pick_iso_gui "$start"); then
                if valid_iso "$picked"; then
                    printf '%s\n' "$picked"
                    return 0
                fi
                gui_error "Please choose a .iso or .xiso file of at least 100 MB."
                start=$(dirname -- "$picked")
            else
                printf 'nfsu2-linux: no disc image selected\n' >&2
                return 1
            fi
        done
    fi
    if [ -t 0 ] || [ "${NFSU2_NO_GUI:-0}" = 1 ]; then
        while :; do
            if picked=$(pick_iso_terminal); then
                if valid_iso "$picked"; then
                    printf '%s\n' "$picked"
                    return 0
                fi
                printf 'nfsu2-linux: not a .iso/.xiso file of at least 100 MB: %s\n' "$picked" >&2
            else
                printf 'nfsu2-linux: no disc image selected\n' >&2
                return 1
            fi
        done
    fi
    fail "No file picker available. Install zenity or kdialog, run from a terminal, or set NFSU2_ISO=/path/to/game.iso."
}

link_iso() {
    iso=$(readlink -f "$1" 2>/dev/null || printf '%s' "$1")
    if ! valid_iso "$iso"; then
        fail "Selected file is not a .iso/.xiso of at least 100 MB: $1"
    fi
    if ! mkdir -p "$iso_dir" 2>/dev/null ||
        ! ln -sfn -- "$iso" "$canonical" 2>/dev/null ||
        ! printf '%s\n' "$iso" > "$marker" 2>/dev/null; then
        fail "Could not link the disc image into $iso_dir. Check folder permissions."
    fi
}

if [ -n "${NFSU2_ISO:-}" ]; then
    iso=$(select_iso) || exit 1
    link_iso "$iso"
elif ! has_game; then
    iso=$(select_iso) || exit 1
    link_iso "$iso"
fi

if [ ! -x "$binary" ]; then
    printf 'nfsu2-linux: game executable not found: %s\n' "$binary" >&2
    exit 1
fi
exec "$binary" "$@"
