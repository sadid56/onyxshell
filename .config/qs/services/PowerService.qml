import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: powerService
    property bool suspendSupported: true

    FileView {
        id: powerStateFile
        path: "/sys/power/state"
        onLoaded: {
            const states = text().trim().split(/\s+/);
            powerService.suspendSupported = states.indexOf("mem") !== -1;
        }
    }

    function execute(action) {
        const home = Quickshell.env("HOME");
        if (action === "lock") {
            Quickshell.execDetached(["hyprlock", "-c", home + "/.config/hypr/config/hyprlock.conf"]);
        } else if (action === "suspend" && suspendSupported) {
            Quickshell.execDetached([home + "/.config/hypr/scripts/suspend.sh"]);
        } else if (action === "logout") {
            Quickshell.execDetached(["hyprctl", "eval", "hl.dispatch(hl.dsp.exit())"]);
        } else if (action === "reboot") {
            Quickshell.execDetached(["systemctl", "reboot"]);
        } else if (action === "shutdown") {
            Quickshell.execDetached(["systemctl", "poweroff"]);
        }
    }
}
