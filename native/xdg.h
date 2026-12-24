#pragma once
#include <filesystem>

// XDG base directories for the Linux host. A file named `portable` beside the executable keeps every data folder
// next to it; otherwise settings, saves/game files, logs and shader cache go to their XDG folders.
namespace app::xdg {

struct Environment {
    const char* home = nullptr;
    const char* config = nullptr;
    const char* data = nullptr;
    const char* state = nullptr;
    const char* cache = nullptr;
};

struct Dirs {
    std::filesystem::path config;
    std::filesystem::path data;
    std::filesystem::path state;
    std::filesystem::path cache;
};

inline std::filesystem::path Base(const char* dir, const char* home, const char* home_fallback) {
    if (dir && *dir && dir[0] == '/') return dir;
    if (home && *home) return std::filesystem::path(home) / home_fallback;
    return std::filesystem::path(home_fallback);
}

inline Dirs Resolve(const std::filesystem::path& exe_dir, bool portable, Environment env) {
    if (portable) return {exe_dir, exe_dir, exe_dir / "logs", exe_dir / "shadercache"};
    constexpr const char* kApp = "underground2";
    return {
        Base(env.config, env.home, ".config") / kApp,
        Base(env.data, env.home, ".local/share") / kApp,
        Base(env.state, env.home, ".local/state") / kApp,
        Base(env.cache, env.home, ".cache") / kApp,
    };
}

inline void Ensure(const Dirs& dirs) {
    std::error_code ec;
    for (const auto& dir : {dirs.config, dirs.data, dirs.state, dirs.cache})
        std::filesystem::create_directories(dir, ec);
}

}  // namespace app::xdg
