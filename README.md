# Need for Speed: Underground 2 for Linux x86-64

An unofficial native Linux port of the original Xbox version of *Need for Speed: Underground 2* (USA). The game's x86 code is statically recompiled to C++ with [XboxXBE-Recomp](https://github.com/TGP482/XboxXBE-Recomp), then built as a native x86-64 executable. Drawing goes through Vulkan, and windowing, input and audio through SDL3. No emulator is involved.

This project derives from [PotatoRecomp/Underground-2-Android](https://github.com/PotatoRecomp/Underground-2-Android), which in turn uses the Android host from [MostWanted-Android](https://github.com/RanggaCasper/MostWanted-Android) and [Black-Android](https://github.com/RanggaCasper/Black-Android). The Linux host adds native XDG folders, portable mode, a Linux settings menu, a background-pause option, and packaging for Arch-based systems. The Android sources remain in the repository so upstream changes are easy to take.

> [!NOTE]
> This repository contains no game assets. You must provide the files from your own legally acquired copy of the USA Xbox disc.

> [!WARNING]
> The port is work in progress. Game-side issues shared with the Android version may still exist.

## Screenshots

<table>
  <tr>
    <td><img src="docs/screenshots/free-roam.png" alt="Free roam with FPS counter" width="420"><br>Free roam with FPS counter</td>
    <td><img src="docs/screenshots/main-menu.png" alt="Main menu" width="420"><br>Main menu</td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/linux-options-graphics.png" alt="Linux Options - Graphics" width="420"><br>Linux Options - Graphics</td>
    <td><img src="docs/screenshots/title-screen.png" alt="Title screen" width="420"><br>Title screen</td>
  </tr>
</table>

## Requirements

- Linux x86-64 with a Vulkan 1.1 driver.
- The USA Xbox disc image (`.iso`), or `default.xbe` with the disc's `NFSUNDER` folder beside it.
- Supported `default.xbe` SHA-1: `428b5a70b9400f19cc5be7679db6c72a6f80a1c9`.

## Build and install

### Arch-based distributions (CachyOS, Arch, Manjaro)

Put the disc image beside the `PKGBUILD`, then build and install:

```bash
makepkg -si
```

The package is intended for the local machine that built it. It installs the launcher to `/usr/bin/nfsu2-linux`, the game executable and libraries to `/usr/lib/nfsu2-linux/`, a `.desktop` file, and an icon. It does not package the disc image. Put your ISO in `$XDG_DATA_HOME/underground2` or one of the folders the launcher searches (such as `~/Downloads`, `~/Games` or the current folder); the launcher links it into the game's data folder before starting. If it is missing, the program shows the folder where it expects it.

### .deb and AppImage packages

After building with `./build.sh`, create both packages with:

```bash
packaging/build-all.sh
```

This writes `dist/nfsu2-linux_0.1.0_amd64.deb` and `dist/nfsu2-linux-0.1.0-x86_64.AppImage`. Both contain the executable, the launcher, the desktop entry, the icon and a private copy of SDL3; neither contains the game files or disc image. Use `VERSION=0.2.0 packaging/build-all.sh` to set another version. Building the packages needs `dpkg-deb` and `appimagetool`.

- **Debian/Ubuntu:** `sudo apt install ./dist/nfsu2-linux_0.1.0_amd64.deb`. The package depends on the Vulkan loader and the C/C++ runtime.
- **AppImage:** `chmod +x dist/nfsu2-linux-0.1.0-x86_64.AppImage` and run it. The AppImage also needs the Vulkan loader installed on the system.

Both launchers look for your own disc image (`.iso` or `.xiso`) in the data folder, the current folder, `~/Downloads`, `~/Games`, `~/Desktop`, `~/Documents`, `~/iso`, home, mounted media and, for the AppImage, the AppImage's folder. Set `NFSU2_ISO=/path/to/game.iso` to choose one explicitly. To use extracted game files instead, put `default.xbe` and the `NFSUNDER` folder in `$XDG_DATA_HOME/underground2` (normally `~/.local/share/underground2`). The `.deb` and AppImage are suitable for uploading to this repository's GitHub Releases page; do not upload game data.

### Other Linux distributions

Install Clang, CMake, Ninja, Git, pkg-config, Python, Vulkan headers/loader, and SDL3. On Debian/Ubuntu the SDL3 package may not be available; CMake fetches and builds SDL3 automatically when the system does not provide it. `build.sh` lists the packages for Arch, Debian/Ubuntu and Fedora.

Put the disc image in `iso/` or `assets/`, then build:

```bash
./build.sh
```

The first build recompiles `default.xbe` and compiles the generated game code; it can take 15 to 60 minutes. The executable is written to `out/build/linux/underground2`. A verbose debug-log build is available with `./build.sh debug`. After changing only the host code, rebuild incrementally with:

```bash
cmake --build out/build/linux --target main
```

Run it from the repository or install it manually. If the ISO is not found, follow the path printed by the program.

## Data folders

Without a `portable` file beside the executable, the game follows the XDG base directories:

| Data | Location |
|---|---|
| Settings (`underground2.toml`, `android.toml`, `layout.toml`) | `$XDG_CONFIG_HOME/underground2` (normally `~/.config/underground2`) |
| Saves (`hdd/`) and disc image/files | `$XDG_DATA_HOME/underground2` (normally `~/.local/share/underground2`) |
| Logs (`underground2.log`) | `$XDG_STATE_HOME/underground2` (normally `~/.local/state/underground2`) |
| Shader cache | `$XDG_CACHE_HOME/underground2` (normally `~/.cache/underground2`) |

For portable mode, create an empty file named `portable` beside the executable. Settings, saves, logs (`logs/`) and the shader cache (`shadercache/`) are then placed beside the executable, as in the Android host. Portable mode also searches for the game in `assets/`, `iso/` and parent folders.

## Features

- **Linux Options** in the game's own OPTIONS menu (main menu and pause menu): Graphics, Keyboard, Controller, Touch Controls and General pages.
- **Graphics**: render resolution, aspect ratio, V-Sync, maximum frame rate, FPS counter, shader preloading, anisotropic filtering, anti-aliasing (FXAA, SSAA 2x), bloom (GLOW), motion blur, fog, rain, particles, road reflections and screen filters.
- **Keyboard and controller**: fully rebindable keyboard and SDL3 controllers, including rumble and controller rebinding.
- **General**: language, audio output (automatic, mono, stereo, 5.1) and background pause.
- **F10 panel**: cheats (max cash, infinite nitrous, ghost cars, max drift points, unlock all, auto shift in drag) and their reset. The Android-only My Music tab is hidden on Linux.
- **Window handling**: F11 or Alt+Enter toggles fullscreen; resolution and display modes are saved in the settings file.
- **Update check**: opens the releases page of this repository.

Touch controls remain available for Linux touchscreens; tilt steering requires a motion sensor.

## Status and testing

The build system, native host, XDG paths, Linux settings rows and packaging are implemented. The game itself is the upstream Android port's recompiled image; game-specific bugs that also affect Android may remain. Run `tests/run.sh` for the Linux host checks.

Logs are in `$XDG_STATE_HOME/underground2` in normal mode, or `logs/` beside the executable in portable mode. Include `underground2.log` when reporting a problem.

## Credits

- [XboxXBE-Recomp](https://github.com/TGP482/XboxXBE-Recomp) by TGP482: static recompiler and portable runtime.
- [Underground-2-Android](https://github.com/PotatoRecomp/Underground-2-Android) by PotatoRecomp: the Android port this Linux version derives from.
- [MostWanted-Android](https://github.com/RanggaCasper/MostWanted-Android), [Black-Android](https://github.com/RanggaCasper/Black-Android) and [ShaolinMonks-Android](https://github.com/RanggaCasper/ShaolinMonks-Android) by RanggaCasper: the host originally behind the Android build.
- [bagasromadon](https://github.com/bagasromadon): button design.
- [imamjoestar87-glitch](https://github.com/imamjoestar87-glitch): GHOST CARS and MAX DRIFT POINTS cheats.
- [SDL](https://github.com/libsdl-org/SDL), [glslang](https://github.com/KhronosGroup/glslang), [toml++](https://github.com/marzer/tomlplusplus) and [Dear ImGui](https://github.com/ocornut/imgui).
- [xemu](https://github.com/xemu-project/xemu) and [Cxbx-Reloaded](https://github.com/Cxbx-Reloaded/Cxbx-Reloaded), used by XboxXBE-Recomp as Xbox hardware and API references.

## License

The project is licensed under the [GNU General Public License v3.0](LICENSE). The SDK in `sdk/` keeps its own MIT license (`sdk/LICENSE`), and the libraries above keep their own licenses.

*Need for Speed* is a trademark of Electronic Arts Inc. This project is not affiliated with or endorsed by them.
