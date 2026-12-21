"""Exercise install, upgrade and reverse sync without a desktop or real user config."""

import os
import shutil
import socket
import subprocess
import tempfile
from pathlib import Path
from textwrap import dedent

ROOT = Path(__file__).resolve().parents[1]


def prepare_environment(home):
    tools = home / "bin"
    tools.mkdir(parents=True)
    (home / "hypr/test").mkdir(parents=True)

    commands = ("matugen", "flock", "hyprctl", "awww", "kitty", "qs", "xdg-mime")
    for name in commands:
        cmd = tools / name
        cmd.write_text('#!/bin/bash\necho "${0##*/} $*" >> "$HOME/log"\n')
        cmd.chmod(0o755)

    return {
        **os.environ,
        "HOME": str(home),
        "PATH": f"{tools}:{os.environ['PATH']}",
        "XDG_CURRENT_DESKTOP": "KDE",
        "XDG_RUNTIME_DIR": str(home),
        "HYPRLAND_INSTANCE_SIGNATURE": "test",
    }


def check_install(cfg, run):
    def install():
        script = dedent("""
            source setup/dotfiles.sh

            confirm() {
                return 0
            }

            print_info() {
                :
            }

            print_step() {
                :
            }

            print_success() {
                :
            }

            print_warn() {
                :
            }

            print_error() {
                exit 1
            }

            has_plasma
            install_dotfiles "$PWD"
        """)
        run("bash", "-ec", script)

    shared = (
        "kdeglobals",
        "mimeapps.list",
        "gtk-3.0/colors.css",
        "kitty/kitty.conf",
        "fish/config.fish",
        "matugen/config.toml",
        "fontconfig/fonts.conf",
        "qt6ct/qt6ct.conf",
        "xdg-desktop-portal/kde-portals.conf",
        "user-dirs.dirs",
    )

    for name in shared:
        (cfg / name).parent.mkdir(parents=True, exist_ok=True)
        (cfg / name).write_text("original")

    install()
    chrome = cfg / "chrome-flags.conf"
    assert chrome.read_bytes() == (ROOT / ".config/chrome-flags.conf").read_bytes()
    chrome.write_text("custom")
    legacy = cfg / "environment.d/qs.conf"
    assert not legacy.exists()

    legacy.parent.mkdir()
    shutil.copy(ROOT / "setup/legacy-qs.conf", legacy)

    install()
    assert not legacy.exists()
    assert list(cfg.glob("onyxshell_backup_*/environment.d/qs.conf"))

    legacy.write_text("custom")

    install()
    assert legacy.read_text() == "custom"
    assert chrome.read_text() == "custom"
    assert (cfg / "hypr/lua/dropdown.lua").is_file()
    assert os.access(cfg / "hypr/scripts/toggle_float.py", os.X_OK)
    assert os.access(cfg / "qs/scripts/clipboard.py", os.X_OK)
    assert not (cfg / "qs/c_tools/Makefile").exists()
    assert all((cfg / name).read_text() == "original" for name in shared)


def check_palette(home, run):
    cfg = home / ".config"
    scripts = cfg / "hypr/scripts"
    image = home / 'blue "sky" $(false).png'
    image.touch()

    run(scripts / "palette.sh", "wallpaper", image, "-t", "none")
    assert (cfg / "qs/current_wallpaper").read_text().strip() == str(image)
    run(scripts / "palette.sh", "color", "#abcdef")
    run(scripts / "palette.sh", "auto")
    run(scripts / "terminal.sh")
    run(scripts / "reload.sh")

    log = (home / "log").read_text()
    assert "xdg-mime" not in log and "qs ipc call shell reloadShell" in log
    assert "matugen color hex #abcdef" in log and "kitty --config" in log
    assert log.count(f'--config {cfg}/hypr/onyx/matugen/config.toml') == 6

    for line in (cfg / "hypr/onyx/matugen/config.toml").read_text().splitlines():
        if line.startswith("output_path"):
            assert line.split("'")[1].startswith(("~/.config/hypr/", "~/.config/qs/"))


def check_night_light(home, env):
    script = home / ".config/qs/scripts/nightlight.sh"
    instance = home / "hypr/test"
    state = instance / "onyx-nightlight.state"
    command = home / ".local/bin/hyprctl"
    command.parent.mkdir(parents=True)
    command.symlink_to(home / "bin/hyprctl")

    def read(*args):
        return subprocess.check_output([script, *args], env=env, text=True).strip()

    state.write_text("60")
    assert read("read") == "off"

    with socket.socket(socket.AF_UNIX) as daemon:
        daemon.bind(str(instance / ".hyprsunset.sock"))
        read("set", "75")
        assert read("read") == "75"
        read("off")
        assert read("read") == "off"
        assert not state.exists()


def check_idle(home, env):
    script = home / ".config/hypr/scripts/idle.sh"
    for name in ("systemctl", "systemd-run", "hypridle", "loginctl"):
        cmd = home / "bin" / name
        cmd.write_text("""#!/bin/bash
echo "$0 $*" >> "$HOME/idle.log"
if [[ $1 == --user && $2 == is-active ]]; then
    [[ $ACTIVE == yes ]]
fi
""")
        cmd.chmod(0o755)

    for action, active in (("start", "no"), ("reload", "yes"), ("lock", "yes")):
        subprocess.run([script, action], env={**env, "ACTIVE": active, "XDG_SESSION_ID": "42"}, check=True)

    log = (home / "idle.log").read_text()
    assert "--unit=onyx-idle-test.service" in log
    assert "systemctl --user restart onyx-idle-test.service" in log
    assert "loginctl lock-session 42" in log


def check_sync(repo, run):
    shutil.copytree(ROOT / ".config", repo / ".config")
    shutil.copy(ROOT / "update.sh", repo)

    run("bash", repo / "update.sh")

    assert not (repo / ".config/hypr/onyx").exists()
    assert not (repo / ".config/kdeglobals").exists()
    assert (repo / ".config/chrome-flags.conf").read_bytes() == (ROOT / ".config/chrome-flags.conf").read_bytes()
    assert (repo / ".config/kitty/kitty.conf").read_text() != "original"


def main():
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp) / "test user"
        env = prepare_environment(home)

        def run(*args):
            subprocess.run(args, env=env, cwd=ROOT, check=True, stdout=subprocess.DEVNULL)

        check_install(home / ".config", run)
        check_idle(home, env)
        check_palette(home, run)
        check_night_light(home, env)
        check_sync(Path(tmp) / "sync", run)

    print("Isolation tests passed")


if __name__ == "__main__":
    main()
