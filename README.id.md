# Need for Speed: Underground 2 — Port Native Linux

🇬🇧 **English version**: lihat [README.md](README.md)

[![Rilis: v0.1.0](https://img.shields.io/badge/Release-v0.1.0-blue.svg)](https://github.com/Zoltraak57/nfsu2-linux/releases)
[![Platform: Linux x86_64](https://img.shields.io/badge/Platform-Linux%20x86__64-orange.svg)](https://kernel.org)
[![Target: Arch / Debian / Ubuntu](https://img.shields.io/badge/Target-Arch%20%7C%20Debian%20%7C%20Ubuntu-87cf3e.svg)](https://www.debian.org)
[![Grafis: Vulkan 1.1](https://img.shields.io/badge/Graphics-Vulkan%201.1-red.svg)](https://www.vulkan.org)
[![Jendela & Input: SDL3](https://img.shields.io/badge/Host-SDL3-blue.svg)](https://libsdl.org)
[![Rekompilasi: XboxXBE-Recomp](https://img.shields.io/badge/Recomp-XboxXBE--Recomp-green.svg)](https://github.com/TGP482/XboxXBE-Recomp)
[![Status: Tahap Pengembangan](https://img.shields.io/badge/Status-Tahap%20Pengembangan-yellow.svg)](https://github.com/Zoltraak57/nfsu2-linux/issues)
[![Lisensi: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

Build desktop native Linux, paket `.deb`, AppImage, dan paket Arch untuk **Need for Speed: Underground 2** (rilis Xbox original USA 2004). Dikelola oleh [Zola Maulana (@Zoltraak57)](https://github.com/Zoltraak57), berbasis [Underground-2-Android milik PotatoRecomp](https://github.com/PotatoRecomp/Underground-2-Android), [proyek host Android milik RanggaCasper](https://github.com/RanggaCasper), dan [XboxXBE-Recomp milik TGP482](https://github.com/TGP482/XboxXBE-Recomp).

Kode x86 game direkompilasi statis ke C++ lalu dibangun sebagai executable native x86-64. Render lewat Vulkan, sedangkan jendela, input, dan audio lewat SDL3. Tanpa emulator atau Wine.

Source Android tetap disimpan di repository supaya perubahan upstream gampang diambil. Host Linux menambahkan folder XDG native, mode portable, menu pengaturan Linux, opsi background pause, dan paket untuk Arch, Debian/Ubuntu, serta AppImage.

> [!IMPORTANT]
> Repository ini tidak berisi aset game. Kamu wajib menyediakan file ISO Xbox USA milikmu sendiri (`.iso` atau `.xiso`). SHA-1 `default.xbe` yang didukung: `428b5a70b9400f19cc5be7679db6c72a6f80a1c9`.

> [!WARNING]
> Port ini masih dalam tahap pengembangan. Bug dari sisi game yang juga ada di versi Android mungkin masih ada.

---

## 📸 Tangkapan Layar

| Free Roam dengan Penghitung FPS | Menu Utama |
|:---:|:---:|
| ![Free Roam dengan Penghitung FPS](docs/screenshots/free-roam.png) | ![Menu Utama](docs/screenshots/main-menu.png) |

| Linux Options: Grafis | Layar Judul |
|:---:|:---:|
| ![Linux Options: Grafis](docs/screenshots/linux-options-graphics.png) | ![Layar Judul](docs/screenshots/title-screen.png) |

---

## 🎮 Cara Pasang

Paket siap pakai tersedia di halaman [GitHub Releases](https://github.com/Zoltraak57/nfsu2-linux/releases). Kamu tetap butuh file ISO game Xbox USA milikmu sendiri; paket ini tidak berisi data game atau ISO.

### Debian / Ubuntu

```bash
sudo apt install ./nfsu2-linux_0.1.0_amd64.deb
nfsu2-linux
```

### AppImage

```bash
chmod +x nfsu2-linux-0.1.0-x86_64.AppImage
./nfsu2-linux-0.1.0-x86_64.AppImage
```

### Distro berbasis Arch (CachyOS, Arch, Manjaro)

Taruh ISO di sebelah `PKGBUILD`, lalu build dan pasang paket lokalnya:

```bash
makepkg -si
```

Launcher membuka dialog pemilih file saat pertama kali dijalankan supaya kamu bisa memilih file ISO Xbox USA milikmu sendiri (`.iso` atau `.xiso`); launcher tidak akan memilih file ISO game lain secara otomatis. Pilihanmu ditautkan ke `$XDG_DATA_HOME/underground2/iso` dan dipakai lagi saat peluncuran berikutnya. Dialog pemilih memakai `zenity` atau `kdialog`, atau bisa lewat terminal. Untuk memilih file tanpa dialog:

```bash
NFSU2_ISO=/path/ke/game.iso nfsu2-linux
```

Untuk mengganti pilihan yang tersimpan nanti, jalankan lagi dengan `NFSU2_ISO` atau hapus `$XDG_DATA_HOME/underground2/iso/.selected-iso`.

Kalau mau pakai file game hasil ekstrak, taruh `default.xbe` dan folder `NFSUNDER` di `$XDG_DATA_HOME/underground2` (biasanya `~/.local/share/underground2`). Kalau file game tidak ditemukan, program akan menampilkan lokasi yang diharapkan.

---

## 📊 Performa & Perangkat

Dibangun dan dites smoke test di CachyOS x86-64 dengan Intel HD Graphics 400 (BSW) memakai Mesa Vulkan 1.2.363. Game berhasil boot sampai layar judul dan intro FMV; validasi gameplay lengkap di CachyOS masih berjalan. Tangkapan layar di atas diambil di mesin ini (36–112 FPS tergantung adegan).

Paket membutuhkan driver Vulkan 1.1 dan loader Vulkan (`libvulkan1` di Debian/Ubuntu).

---

## 🎮 Kontrol

Default menyetir pakai **WASD** untuk belok dan gas, **Space/K** untuk A, **L** untuk B, **J** untuk X, **I** untuk Y, **Q/E** untuk trigger, **O/U** untuk black/white, **Enter/Escape** untuk START, **Backspace/Tab** untuk BACK, **C/V** untuk tombol thumb, **T/F/G/H** atau numpad untuk kamera, dan **tombol panah** untuk d-pad. Gamepad SDL3 standar langsung terdeteksi otomatis, termasuk rumble.

Buka **OPTIONS → Linux Options** dari menu utama atau menu pause untuk mengatur **Graphics**, **Keyboard**, **Controller**, **Touch Controls**, dan **General**. Semua binding keyboard dan controller bisa diubah ulang. **F10** membuka panel cheat (tab My Music khusus Android disembunyikan di Linux). **F11** atau **Alt+Enter** untuk toggle layar penuh.

Kontrol sentuh tetap tersedia untuk layar sentuh Linux; tilt steering membutuhkan motion sensor.

---

## 🛠️ Kompilasi dari Source

Pasang Clang, CMake, Ninja, Git, pkg-config, Python, header/loader Vulkan, dan SDL3 (CMake bisa mengambil dan membangun SDL3 kalau sistem tidak menyediakannya). Taruh ISO Xbox USA di `iso/` atau `assets/`, lalu build:

```bash
git clone https://github.com/Zoltraak57/nfsu2-linux.git
cd nfsu2-linux
./build.sh
```

Build pertama makan waktu 15–60 menit karena merekompilasi `default.xbe` dan kode game hasil generate. Executable ditulis ke `out/build/linux/underground2`. Pakai `./build.sh debug` untuk build dengan log debug; setelah mengubah host saja, rebuild dengan:

```bash
cmake --build out/build/linux --target main
```

Untuk membuat kedua paket:

```bash
packaging/build-all.sh
```

Hasilnya `dist/nfsu2-linux_0.1.0_amd64.deb` dan `dist/nfsu2-linux-0.1.0-x86_64.AppImage`; atur `VERSION` untuk versi lain. Butuh `dpkg-deb` dan `appimagetool`. `build.sh` mencantumkan nama paket untuk Arch, Debian/Ubuntu, dan Fedora. Jalankan `tests/run.sh` untuk tes host Linux dan launcher.

---

## 📁 Lokasi Berkas

Tanpa file `portable` di sebelah executable, game mengikuti direktori dasar XDG:

| Data | Lokasi |
|---|---|
| Pengaturan (`underground2.toml`, `android.toml`, `layout.toml`) | `$XDG_CONFIG_HOME/underground2` (biasanya `~/.config/underground2`) |
| Save (`hdd/`), ISO, dan file game | `$XDG_DATA_HOME/underground2` (biasanya `~/.local/share/underground2`) |
| Log (`underground2.log`) | `$XDG_STATE_HOME/underground2` (biasanya `~/.local/state/underground2`) |
| Cache shader | `$XDG_CACHE_HOME/underground2` (biasanya `~/.cache/underground2`) |

Untuk mode portable, buat file kosong bernama `portable` di sebelah executable. Pengaturan, save, log (`logs/`), dan cache shader (`shadercache/`) akan disimpan di sebelah executable. Mode portable juga mencari game di `assets/`, `iso/`, dan folder induknya.

---

## ⭐ Dukungan

* ⭐ **GitHub Star**: [Zoltraak57/nfsu2-linux](https://github.com/Zoltraak57/nfsu2-linux)
* 🐞 **Issues**: [GitHub Issues](https://github.com/Zoltraak57/nfsu2-linux/issues)
* 📦 **Releases**: [GitHub Releases](https://github.com/Zoltraak57/nfsu2-linux/releases)

Kalau melaporkan masalah, sertakan `underground2.log` dari `$XDG_STATE_HOME/underground2` (atau `logs/` di sebelah executable untuk mode portable).

---

## 📜 Kredit & Lisensi

* **Maintainer Port Linux**: [Zola Maulana (@Zoltraak57)](https://github.com/Zoltraak57)
* **Port Android Upstream**: [PotatoRecomp/Underground-2-Android](https://github.com/PotatoRecomp/Underground-2-Android)
* **Host Android Awal**: [MostWanted-Android](https://github.com/RanggaCasper/MostWanted-Android), [Black-Android](https://github.com/RanggaCasper/Black-Android), dan [ShaolinMonks-Android](https://github.com/RanggaCasper/ShaolinMonks-Android) dari RanggaCasper
* **Static Recompiler Xbox**: [TGP482/XboxXBE-Recomp](https://github.com/TGP482/XboxXBE-Recomp)
* **Desain Tombol**: [bagasromadon](https://github.com/bagasromadon)
* **Cheat**: [imamjoestar87-glitch](https://github.com/imamjoestar87-glitch) (GHOST CARS dan MAX DRIFT POINTS)
* **Pustaka**: [SDL](https://github.com/libsdl-org/SDL), [glslang](https://github.com/KhronosGroup/glslang), [toml++](https://github.com/marzer/tomlplusplus), dan [Dear ImGui](https://github.com/ocornut/imgui)
* **Referensi Xbox**: [xemu](https://github.com/xemu-project/xemu) dan [Cxbx-Reloaded](https://github.com/Cxbx-Reloaded/Cxbx-Reloaded)

Proyek ini dilisensikan di bawah [GNU General Public License v3.0](LICENSE). SDK di `sdk/` memakai lisensi MIT sendiri (`sdk/LICENSE`), dan pustaka di atas memakai lisensinya masing-masing.

*Need for Speed* adalah merek dagang Electronic Arts Inc. Proyek ini tidak terafiliasi dengan atau didukung oleh EA. Kamu butuh disc game Xbox milikmu sendiri yang didapat secara legal untuk bermain.
