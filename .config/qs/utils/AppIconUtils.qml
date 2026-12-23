import QtQuick

QtObject {
    id: appIconUtils

    function mapClassToIcon(cls, title) {
        if (!cls)
            return ""
        cls = cls.toLowerCase()
        title = (title || "").toLowerCase()

        // Terminals
        if (cls === "kitty" || cls === "alacritty" || cls === "wezterm" || cls === "foot" || cls === "kitty-dropdown" || cls === "ghostty") {
            if (title.indexOf("lazygit") !== -1)
                return "󰊢"
            if (title.indexOf("lazydocker") !== -1 || title.indexOf("k9s") !== -1)
                return "󰡨"
            if (title.indexOf("nvim") !== -1 || title.indexOf("vim") !== -1)
                return ""
            if (title.indexOf("btop") !== -1 || title.indexOf("htop") !== -1)
                return ""
            if (title.indexOf("yazi") !== -1)
                return "󰇥"
            return ""
        }

        // Editors & IDEs
        if (cls === "code" || cls === "code-url-handler" || cls.indexOf("cursor") !== -1 || cls === "vscodium" || cls === "zed")
            return "󰨞"
        if (cls.indexOf("antigravity") !== -1)
            return ""
        if (cls.indexOf("jetbrains-") === 0 || cls === "idea")
            return "󰘦"
        if (cls === "emacs")
            return ""
        if (cls === "neovim" || cls === "nvim")
            return ""

        // Browsers
        if (cls.indexOf("brave") !== -1)
            return "󰈹"
        if (cls === "firefox" || cls.indexOf("zen") !== -1 || cls.indexOf("librewolf") !== -1)
            return "󰈹"
        if (cls === "google-chrome" || cls === "chromium" || cls.indexOf("vivaldi") !== -1)
            return ""

        // Dev tools, DB, Git, AI
        if (cls === "postman" || cls === "insomnia" || cls === "bruno")
            return "󱂛"
        if (cls.indexOf("docker") === 0 || cls === "podman-desktop")
            return "󰡨"
        if (cls === "github-desktop" || cls === "gitkraken" || cls === "lazygit")
            return ""
        if (cls === "dbeaver" || cls.indexOf("mongodb") !== -1 || cls === "datagrip" || cls === "tableplus" || cls === "beekeeper-studio")
            return "󰆼"
        if (cls.indexOf("ollama") !== -1 || cls.indexOf("lm-studio") !== -1 || cls.indexOf("claude") !== -1)
            return "󰧑"

        // Gaming & Launchers
        if (cls === "steam" || cls.indexOf("steam_app") === 0)
            return "󰓓"
        if (cls.indexOf("heroic") !== -1 || cls === "lutris" || cls === "bottles" || cls === "itch")
            return "󰊴"
        if (cls.indexOf("prismlauncher") !== -1 || cls.indexOf("minecraft") !== -1)
            return "󰍳"
        if (cls === "retroarch")
            return "󰮂"
        if (cls === "mangohud" || cls === "goverlay")
            return "󰓅"

        // Media, VM, Streaming
        if (cls === "spotify" || title.indexOf("spotify") !== -1)
            return ""
        if (cls.indexOf("kdenlive") !== -1 || title.indexOf("kdenlive") !== -1 || cls === "org.kde.kdenlive")
            return ""
        if (cls.indexOf("qemu") !== -1 || cls.indexOf("virt-manager") !== -1 || cls.indexOf("virtualbox") !== -1 || cls.indexOf("quickemu") !== -1 || cls.indexOf("boxes") !== -1 || cls.indexOf("looking-glass") !== -1 || title.indexOf("virtual machine") !== -1)
            return ""
        if (cls === "vlc" || cls === "mpv")
            return "󰕼"
        if (cls === "com.obsproject.studio" || cls.indexOf("obs") !== -1)
            return "󰑋"
        if (cls.indexOf("blender") !== -1 || cls === "gimp" || cls === "inkscape" || cls === "figma")
            return "󰏘"

        // Comms
        if (cls === "discord" || cls === "vesktop" || cls === "webcord" || cls === "legcord")
            return ""
        if (cls === "org.telegram.desktop" || cls === "telegram-desktop")
            return ""
        if (cls === "slack")
            return "󰒱"
        if (cls === "teams-for-linux")
            return "󰊻"
        if (cls === "zoom")
            return ""

        // Notes, Files, Docs, Security
        if (cls === "obsidian" || cls === "notion-app" || cls === "logseq")
            return "󱓧"
        if (cls === "thunar" || cls.indexOf("dolphin") !== -1 || cls.indexOf("nautilus") !== -1 || cls === "pcmanfm")
            return ""
        if (cls.indexOf("bitwarden") !== -1 || cls === "keepassxc")
            return "󰌾"
        if (cls.indexOf("qbittorrent") !== -1 || cls === "transmission-gtk")
            return "󰇚"
        if (cls === "zathura" || cls === "org.kde.okular" || cls === "evince")
            return "󰈦"

        // System & Utilities
        if (cls.indexOf("mission-center") !== -1 || cls.indexOf("system-monitor") !== -1 || cls === "btop")
            return "󰍛"
        if (cls.indexOf("clock") !== -1 || title.indexOf("clock") !== -1)
            return ""
        if (cls.indexOf("calendar") !== -1 || cls === "morgen" || cls === "korganizer" || title.indexOf("calendar") !== -1)
            return "󰸗"
        if (cls.indexOf("calc") !== -1 || cls.indexOf("qalculate") !== -1 || cls === "speedcrunch" || title.indexOf("calculator") !== -1)
            return "󰪚"
        if (cls.indexOf("pavucontrol") !== -1)
            return "󰕾"
        if (cls === "blueman-manager")
            return "󰂯"
        if (cls === "nm-connection-editor")
            return "󰤨"
        if (cls.indexOf("localsend") !== -1 || title.indexOf("localsend") !== -1)
            return ""

        return ""
    }
}
