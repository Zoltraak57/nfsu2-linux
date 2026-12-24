#include <cassert>
#include <cstring>
#include <filesystem>
#include <iostream>
#include <unistd.h>

#include "common/menu.h"
#include "common/options.h"
#include "update_url.h"
#include "xdg.h"

namespace fs = std::filesystem;

namespace {

#ifndef __ANDROID__
void TestPortablePaths() {
    const fs::path exe = "/opt/underground2";
    const auto dirs = app::xdg::Resolve(exe, true, {});
    assert(dirs.config == exe);
    assert(dirs.data == exe);
    assert(dirs.state == exe / "logs");
    assert(dirs.cache == exe / "shadercache");
}

void TestXdgPaths() {
    app::xdg::Environment env{};
    env.home = "/home/player";
    env.config = "/tmp/config-root";
    env.data = "/tmp/data-root";
    env.state = "/tmp/state-root";
    env.cache = "/tmp/cache-root";
    const auto dirs = app::xdg::Resolve("/usr/bin", false, env);
    assert(dirs.config == "/tmp/config-root/underground2");
    assert(dirs.data == "/tmp/data-root/underground2");
    assert(dirs.state == "/tmp/state-root/underground2");
    assert(dirs.cache == "/tmp/cache-root/underground2");
}

void TestXdgHomeFallbacks() {
    app::xdg::Environment env{};
    env.home = "/home/player";
    const auto dirs = app::xdg::Resolve("/usr/bin", false, env);
    assert(dirs.config == "/home/player/.config/underground2");
    assert(dirs.data == "/home/player/.local/share/underground2");
    assert(dirs.state == "/home/player/.local/state/underground2");
    assert(dirs.cache == "/home/player/.cache/underground2");
}

void TestRelativeXdgIgnored() {
    app::xdg::Environment env{};
    env.home = "/home/player";
    env.config = "relative/config";
    env.data = "relative/data";
    env.state = "relative/state";
    env.cache = "relative/cache";
    const auto dirs = app::xdg::Resolve("/usr/bin", false, env);
    assert(dirs.config == "/home/player/.config/underground2");
    assert(dirs.data == "/home/player/.local/share/underground2");
    assert(dirs.state == "/home/player/.local/state/underground2");
    assert(dirs.cache == "/home/player/.cache/underground2");
}

void TestEnsureDirs() {
    const fs::path root = fs::temp_directory_path() / ("nfsu2-xdg-test-" + std::to_string(getpid()));
    std::error_code ec;
    fs::remove_all(root, ec);
    const app::xdg::Dirs dirs{root / "config", root / "data", root / "state", root / "cache"};
    app::xdg::Ensure(dirs);
    assert(fs::is_directory(dirs.config));
    assert(fs::is_directory(dirs.data));
    assert(fs::is_directory(dirs.state));
    assert(fs::is_directory(dirs.cache));
    fs::remove_all(root, ec);
}
#endif

void TestBackgroundPauseOption() {
    const game::Options defaults;
    assert(defaults.background_pause);
    assert(game::ShouldPauseInBackground(false, defaults.background_pause));
    assert(!game::ShouldPauseInBackground(true, defaults.background_pause));
    assert(!game::ShouldPauseInBackground(false, false));
}

void TestLinuxPanelAndUpdateUrl() {
#ifdef __ANDROID__
    assert(app::kMyMusicEnabled);
#else
    assert(!app::kMyMusicEnabled);
#endif
    assert(std::strcmp(host::kUpdateUrl, "https://github.com/Zoltraak57/nfsu2-linux/releases/latest") == 0);
}

}  // namespace

int main() {
#ifndef __ANDROID__
    TestPortablePaths();
    TestXdgPaths();
    TestXdgHomeFallbacks();
    TestRelativeXdgIgnored();
    TestEnsureDirs();
#endif
    TestBackgroundPauseOption();
    TestLinuxPanelAndUpdateUrl();
    std::cout << "linux tests passed\n";
    return 0;
}
