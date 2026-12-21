"""Uninstall regression tests. Use an isolated HOME and fake package commands."""

import os
import shutil
import subprocess
import tempfile
from pathlib import Path
from textwrap import dedent

ROOT = Path(__file__).resolve().parents[1]


def prepare_repo(home):
    repo = home / "repo"
    (repo / "setup").mkdir(parents=True)
    shutil.copy(ROOT / "uninstall.sh", repo)
    portal = ".config/xdg-desktop-portal"
    shutil.copytree(ROOT / portal, repo / portal)

    # Use the real detector with a temporary os-release for each distro.
    detector = (ROOT / "setup/detect.sh").read_text().replace("/etc/", '"$HOME"/')
    (repo / "setup/detect.sh").write_text(detector)
    return repo


def prepare_commands(tools):
    tools.mkdir(parents=True)
    commands = {
        "pacman": """
            if [[ $1 == -Qq ]]; then
                case "$2" in
                    hyprland|quickshell|pipewire|networkmanager) echo "$2" ;;
                esac
            else
                [[ $2 == --print && -z $FAIL_PREVIEW ]]
            fi
        """,
        "rpm": """
            if [[ $1 == -q ]]; then
                case "$4" in
                    hyprland|matugen|pipewire) echo "$4" ;;
                esac
            else
                [[ $1 == -e && $2 == --test && $3 == matugen && -z $FAIL_PREVIEW ]]
            fi
        """,
        "cargo": """
            if [[ $* == 'install --list' ]]; then
                echo 'matugen v4.2.0:'
            else
                echo "cargo $*" >> "$HOME/transaction"
            fi
        """,
        "sudo": 'echo "$*" >> "$HOME/transaction"',
    }

    for name, body in commands.items():
        path = tools / name
        path.write_text("#!/bin/bash\n" + dedent(body).strip() + "\n")
        path.chmod(0o755)


def prepare_configs(home):
    cfg = home / ".config"
    files = (
        "hypr/hyprland.lua",
        "hypr/scripts/start_qs.sh",
        "hypr/scripts/terminal.sh",
        "qs/shell.qml",
        "qs/core/IpcService.qml",
        "hypr/onyx/kitty/kitty.conf",
        "xdg-desktop-portal/hyprland-portals.conf",
    )

    for name in files:
        (cfg / name).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(ROOT / ".config" / name.removeprefix("hypr/onyx/"), cfg / name)

    (cfg / "chrome-flags.conf").write_text("custom")
    (cfg / "kdeglobals").write_text("unchanged")
    (cfg / "hypr/onyx/fish").symlink_to(home)
    return cfg


def check_arch(run, cfg, transaction):
    run("\n\n")
    run("q\n")
    run("1\n2\nno\n")
    run("2\n2\nUNINSTALL\n", FAIL_PREVIEW="1", ok=False)
    run("", HYPRLAND_INSTANCE_SIGNATURE="live", ok=False)

    plan = run("999\n1 3 1\n2\n", "--dry-run")
    assert plan.count("  Archive ") == 1 and "Remove package quickshell" in plan
    assert not transaction.exists() and not list(cfg.glob("onyxshell_uninstall_*"))

    run("3\n2 2\nUNINSTALL\n")
    assert transaction.read_text() == "pacman -R quickshell\n"
    (archive,) = cfg.glob("onyxshell_uninstall_*")
    assert (archive / "hypr/onyx/kitty/kitty.conf").exists()
    assert not (cfg / "hypr/onyx/kitty").exists()
    assert (cfg / "hypr/onyx/fish").is_symlink()
    assert (cfg / "hypr/hyprland.lua").exists() and (cfg / "qs/shell.qml").exists()
    assert (cfg / "chrome-flags.conf").read_text() == "custom"
    assert (cfg / "kdeglobals").read_text() == "unchanged"

    run("2\n\nUNINSTALL\n")
    assert not (cfg / "qs").exists() and (cfg / "hypr").exists()
    assert transaction.read_text() == "pacman -R quickshell\n"


def check_rpm(run, cfg, transaction, release):
    for distro in ("fedora", "nobara", "opensuse-tumbleweed", "opensuse-leap"):
        release.write_text(f"ID={distro}\n")
        transaction.write_text("")
        run("1\n2\nUNINSTALL\n", FAIL_PREVIEW="1", ok=False)
        assert (cfg / "hypr").exists()

        preview = run("\n2 3\n", "--dry-run")
        assert "via rpm" in preview and "cargo:matugen" in preview
        run("\n2\nno\n")
        assert not transaction.read_text()

        run("\n2 3\nUNINSTALL\n")
        assert transaction.read_text() == "rpm -e matugen\ncargo uninstall matugen\n"

        transaction.write_text("")
        run("\n3\nUNINSTALL\n")
        assert transaction.read_text() == "cargo uninstall matugen\n"


def main():
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp) / "home with spaces"
        repo = prepare_repo(home)
        tools = home / "bin"
        prepare_commands(tools)
        cfg = prepare_configs(home)
        release = home / "os-release"
        transaction = home / "transaction"

        env = {
            **os.environ,
            "HOME": str(home),
            "PATH": f"{tools}:/usr/bin:/bin",
            "HYPRLAND_INSTANCE_SIGNATURE": "",
            "XDG_CURRENT_DESKTOP": "KDE",
        }

        def run(keys, *args, ok=True, **extra):
            result = subprocess.run(
                [repo / "uninstall.sh", *args],
                env={**env, **extra},
                input=keys,
                text=True,
                capture_output=True,
                timeout=5,
            )
            assert (result.returncode == 0) == ok, (result.stdout, result.stderr)
            assert "pipewire" not in result.stdout
            assert "networkmanager" not in result.stdout
            return result.stdout

        release.write_text("ID=arch\n")
        check_arch(run, cfg, transaction)
        check_rpm(run, cfg, transaction, release)

        release.write_text("ID=unknown\n")
        assert "No supported system package" in run("\n")

    print("Uninstall tests passed")


if __name__ == "__main__":
    main()
