# Maintainer: Zoltraak57 <https://github.com/Zoltraak57>
# Local-only package: build it on the machine where it will run, with your own
# legally acquired USA disc image beside this file:
#   makepkg -si
pkgname=nfsu2-linux
pkgver=0.1.0
pkgrel=1
pkgdesc="Unofficial native Linux x86-64 port of Need for Speed: Underground 2 (Xbox)"
arch=('x86_64')
url="https://github.com/Zoltraak57/nfsu2-linux"
license=('GPL-3.0-only')
depends=('sdl3' 'vulkan-icd-loader')
makedepends=('clang' 'lld' 'cmake' 'ninja' 'git' 'pkgconf' 'python' 'vulkan-headers')
source=()
options=('!debug')

_repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

pkgver() {
    cd "$_repo_root"
    git describe --tags --always --dirty 2>/dev/null | sed 's/^v//;s/-/./g' || printf '%s' "$pkgver"
}

prepare() {
    cd "$_repo_root"
    if [[ -f assets/default.xbe || -d assets/NFSUNDER || -n "$(find assets iso -maxdepth 1 -type f -iname '*.iso' 2>/dev/null -print -quit 2>/dev/null)" ]]; then
        return 0
    fi
    local -a isos=()
    shopt -s nullglob
    isos=("$_repo_root"/*.iso)
    shopt -u nullglob
    if ((${#isos[@]})); then
        mkdir -p iso
        ln -sfn "${isos[0]}" "iso/$(basename "${isos[0]}")"
    fi
}

build() {
    cd "$_repo_root"
    ./build.sh
}

package() {
    install -Dm755 "$_repo_root/out/build/linux/underground2" "$pkgdir/usr/lib/nfsu2-linux/underground2"
    install -Dm755 "$_repo_root/packaging/nfsu2-linux-launcher.sh" "$pkgdir/usr/bin/nfsu2-linux"
    install -Dm644 "$_repo_root/packaging/nfsu2-linux.desktop" \
        "$pkgdir/usr/share/applications/nfsu2-linux.desktop"
    install -Dm644 "$_repo_root/packaging/nfsu2-linux.png" \
        "$pkgdir/usr/share/icons/hicolor/256x256/apps/nfsu2-linux.png"
    install -Dm644 "$_repo_root/LICENSE" "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
