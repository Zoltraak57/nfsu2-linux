# Need for Speed: Underground 2 — Native Linux Port

🇮🇩 **Bahasa Indonesia**: lihat [README.id.md](README.id.md)

[![Release: v0.1.0](https://img.shields.io/badge/Release-v0.1.0-blue.svg)](https://github.com/Zoltraak57/nfsu2-linux/releases)
[![Platform: Linux x86_64](https://img.shields.io/badge/Platform-Linux%20x86__64-orange.svg)](https://kernel.org)
[![Target: Arch / Debian / Ubuntu](https://img.shields.io/badge/Target-Arch%20%7C%20Debian%20%7C%20Ubuntu-87cf3e.svg)](https://www.debian.org)
[![Graphics: Vulkan 1.1](https://img.shields.io/badge/Graphics-Vulkan%201.1-red.svg)](https://www.vulkan.org)
[![Window & Input: SDL3](https://img.shields.io/badge/Host-SDL3-blue.svg)](https://libsdl.org)
[![Recomp: XboxXBE-Recomp](https://img.shields.io/badge/Recomp-XboxXBE--Recomp-green.svg)](https://github.com/TGP482/XboxXBE-Recomp)
[![Status: Work in Progress](https://img.shields.io/badge/Status-Work%20in%20Progress-yellow.svg)](https://github.com/Zoltraak57/nfsu2-linux/issues)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

Native Linux desktop build, `.deb`, AppImage and Arch package of **Need for Speed: Underground 2** (2004 original Xbox USA release). Maintained by [Zola Maulana (@Zoltraak57)](https://github.com/Zoltraak57), based on [PotatoRecomp's Underground-2-Android](https://github.com/PotatoRecomp/Underground-2-Android), [RanggaCasper's Android host projects](https://github.com/RanggaCasper), and [TGP482's XboxXBE-Recomp](https://github.com/TGP482/XboxXBE-Recomp).

The game's x86 code is statically recompiled to C++ and built as a native x86-64 executable. Drawing goes through Vulkan, and windowing, input and audio through SDL3. No emulator or Wine is involved.

The Android sources remain in the repository so upstream changes are easy to take. The Linux host adds native XDG folders, portable mode, a Linux settings menu, a background-pause option, and packages for Arch, Debian/Ubuntu and AppImage.

> [!IMPORTANT]
> This repository contains no game assets. You must provide your own legally acquired USA Xbox disc image (`.iso` or `.xiso`). Supported `default.xbe` SHA-1: `428b5a70b9400f19cc5be7679db6c72a6f80a1c9`.

---

## 📸 Screenshots

| Free Roam with FPS Counter | Main Menu |
|:---:|:---:|
| ![Free Roam with FPS Counter](docs/screenshots/free-roam.png) | ![Main Menu](docs/screenshots/main-menu.png) |

| Linux Options: Graphics | Title Screen |
|:---:|:---:|
| ![Linux Options: Graphics](docs/screenshots/linux-options-graphics.png) | ![Title Screen](docs/screenshots/title-screen.png) |

---

## 🎮 Installation

Prebuilt packages are available on the [GitHub Releases](https://github.com/Zoltraak57/nfsu2-linux/releases) page. You still need your own USA Xbox game ISO; the packages contain no game data or disc image.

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

### Arch-based distributions (CachyOS, Arch, Manjaro)

Put the disc image beside the `PKGBUILD`, then build and install the local package:

```bash
makepkg -si
```

The launcher opens a file picker on first start so you can choose your own USA Xbox disc image (`.iso` or `.xiso`); it never auto-selects ISO files from other games. Your choice is linked into `$XDG_DATA_HOME/underground2/iso` and reused on later launches. The picker uses `zenity` or `kdialog`, or prompts in a terminal. To choose a file without the picker:

```bash
NFSU2_ISO=/path/to/game.iso nfsu2-linux
```

To change the saved choice later, run with `NFSU2_ISO` again or delete `$XDG_DATA_HOME/underground2/iso/.selected-iso`.

To use extracted game files instead, put `default.xbe` and the `NFSUNDER` folder in `$XDG_DATA_HOME/underground2` (normally `~/.local/share/underground2`). If the game files are missing, the program shows where it expects them.

---

## 📊 Performance & Hardware

Built and smoke-tested on CachyOS x86-64 with an Intel HD Graphics 400 (BSW) using Mesa Vulkan 1.2.363. The game boots to the title screen and intro FMV; full gameplay validation on CachyOS is still in progress. The screenshots above were captured on this machine (36–112 FPS depending on the scene).

The packages need a Vulkan 1.1 driver and the Vulkan loader (`libvulkan1` on Debian/Ubuntu).

---

## 🎮 Controls

Driving defaults to **WASD** for steering and throttle, **Space/K** for A, **L** for B, **J** for X, **I** for Y, **Q/E** for the triggers, **O/U** for black/white, **Enter/Escape** for START, **Backspace/Tab** for BACK, **C/V** for the thumb buttons, **T/F/G/H** or the numpad for the camera, and the **arrow keys** for the d-pad. Standard SDL3 controllers are detected automatically, including rumble.

Open **OPTIONS → Linux Options** from the main menu or pause menu to configure **Graphics**, **Keyboard**, **Controller**, **Touch Controls** and **General**. Every keyboard and controller binding can be rebound. **F10** opens the cheats panel (the Android-only My Music tab is hidden on Linux). **F11** or **Alt+Enter** toggles fullscreen.

Touch controls remain available for Linux touchscreens; tilt steering requires a motion sensor.

---

## 🛠️ Building from Source

Install Clang, CMake, Ninja, Git, pkg-config, Python, Vulkan headers/loader and SDL3 (CMake can fetch and build SDL3 when the system does not provide it). Put your USA Xbox ISO in `iso/` or `assets/`, then build:

```bash
git clone https://github.com/Zoltraak57/nfsu2-linux.git
cd nfsu2-linux
./build.sh
```

The first build takes 15 to 60 minutes because it recompiles `default.xbe` and compiles the generated game code. The executable is written to `out/build/linux/underground2`. Use `./build.sh debug` for a verbose debug-log build; after host-only edits, rebuild with:

```bash
cmake --build out/build/linux --target main
```

To build both packages:

```bash
packaging/build-all.sh
```

This writes `dist/nfsu2-linux_0.1.0_amd64.deb` and `dist/nfsu2-linux-0.1.0-x86_64.AppImage`; set `VERSION` to build another version. It needs `dpkg-deb` and `appimagetool`. `build.sh` lists the package names for Arch, Debian/Ubuntu and Fedora. Run `tests/run.sh` for the Linux host and launcher checks.

---

## 📁 File Locations

Without a `portable` file beside the executable, the game follows the XDG base directories:

| Data | Location |
|---|---|
| Settings (`underground2.toml`, `android.toml`, `layout.toml`) | `$XDG_CONFIG_HOME/underground2` (normally `~/.config/underground2`) |
| Saves (`hdd/`), disc image and game files | `$XDG_DATA_HOME/underground2` (normally `~/.local/share/underground2`) |
| Logs (`underground2.log`) | `$XDG_STATE_HOME/underground2` (normally `~/.local/state/underground2`) |
| Shader cache | `$XDG_CACHE_HOME/underground2` (normally `~/.cache/underground2`) |

For portable mode, create an empty file named `portable` beside the executable. Settings, saves, logs (`logs/`) and the shader cache (`shadercache/`) are then stored beside the executable. Portable mode also searches for the game in `assets/`, `iso/` and parent folders.

---

## ⭐ Support

* ⭐ **GitHub Star**: [Zoltraak57/nfsu2-linux](https://github.com/Zoltraak57/nfsu2-linux)
* 🐞 **Issues**: [GitHub Issues](https://github.com/Zoltraak57/nfsu2-linux/issues)
* 📦 **Releases**: [GitHub Releases](https://github.com/Zoltraak57/nfsu2-linux/releases)

When reporting a problem, include `underground2.log` from `$XDG_STATE_HOME/underground2` (or `logs/` beside the executable in portable mode).

---

## 📜 Credits & License

* **Linux Port Maintainer**: [Zola Maulana (@Zoltraak57)](https://github.com/Zoltraak57)
* **Upstream Android Port**: [PotatoRecomp/Underground-2-Android](https://github.com/PotatoRecomp/Underground-2-Android)
* **Original Android Hosts**: [MostWanted-Android](https://github.com/RanggaCasper/MostWanted-Android), [Black-Android](https://github.com/RanggaCasper/Black-Android) and [ShaolinMonks-Android](https://github.com/RanggaCasper/ShaolinMonks-Android) by RanggaCasper
* **Xbox Static Recompiler**: [TGP482/XboxXBE-Recomp](https://github.com/TGP482/XboxXBE-Recomp)
* **Inspiration Port**: [Katon17/nfsmw-linux](https://github.com/Katon17/nfsmw-linux)
* **Button Design**: [bagasromadon](https://github.com/bagasromadon)
* **Cheats**: [imamjoestar87-glitch](https://github.com/imamjoestar87-glitch) (GHOST CARS and MAX DRIFT POINTS)
* **Libraries**: [SDL](https://github.com/libsdl-org/SDL), [glslang](https://github.com/KhronosGroup/glslang), [toml++](https://github.com/marzer/tomlplusplus) and [Dear ImGui](https://github.com/ocornut/imgui)
* **Xbox References**: [xemu](https://github.com/xemu-project/xemu) and [Cxbx-Reloaded](https://github.com/Cxbx-Reloaded/Cxbx-Reloaded)

The project is licensed under the [GNU General Public License v3.0](LICENSE). The SDK in `sdk/` keeps its own MIT license (`sdk/LICENSE`), and the libraries above keep their own licenses.

*Need for Speed* is a trademark of Electronic Arts Inc. This project is not affiliated with or endorsed by them. You need your own legally acquired Xbox game disc to play.
