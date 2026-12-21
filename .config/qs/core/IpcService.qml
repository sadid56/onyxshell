import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: ipcServiceRoot

    property var popupManager: null
    property var statusBar: null
    property var theme: null

    property var handler: IpcHandler {
        target: "shell"

        function reloadShell(): void {
            Qt.callLater(() => Quickshell.reload(true));
        }

        function toggleLauncher(): void {
            toggleDashboard();
        }

        function toggleDashboard(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.dashboardLoader);
            }
        }

        function toggleMedia(): void {
            if (ipcServiceRoot.popupManager) {
                var mediaX = ipcServiceRoot.statusBar ? ipcServiceRoot.statusBar.getMediaX() : undefined;
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.mediaLoader, mediaX);
            }
        }

        function toggleNotifications(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.notifsLoader);
            }
        }

        function toggleClipboard(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.clipboardLoader);
            }
        }

        function toggleEmoji(): void {
        }

        function toggleWallpaperSelector(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.wallpaperSelectorLoader);
            }
        }

        function toggleBar(): void {
            if (ipcServiceRoot.statusBar) {
                ipcServiceRoot.statusBar.visible = !ipcServiceRoot.statusBar.visible;
            }
        }

        function togglePowerMenu(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.powerMenuLoader);
            }
        }

        function toggleSettings(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.settingsLoader);
            }
        }

        function showOsd(kind: string, value: int): void {
            if (!ipcServiceRoot.popupManager || !ipcServiceRoot.popupManager.osdPopup) return;
            var osd = ipcServiceRoot.popupManager.osdPopup;
            if (kind === "brightness") osd.showBrightness(value);
            else if (kind === "nightlight") osd.showNightLight(value, value > 0);
            else if (kind === "volume") osd.showVolume(value, value === 0);
            else osd.show(kind, "system/info.svg", value, 100, false);
        }

        function toggleAltTab(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleAltTab();
            }
        }

        function toggleAltTabPrev(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleAltTabPrev();
            }
        }

        function quickSwitchAltTab(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.quickSwitchAltTab();
            }
        }

        function closeAltTab(): void {
            if (ipcServiceRoot.popupManager && ipcServiceRoot.popupManager.altTab) {
                ipcServiceRoot.popupManager.altTab.selectAndClose();
            }
        }

        function reloadTheme(): void {
            if (ipcServiceRoot.theme && typeof ipcServiceRoot.theme.reloadColors === "function") {
                ipcServiceRoot.theme.reloadColors();
            }
        }

        function confirmShutdown(): void {
            if (ipcServiceRoot.popupManager && ipcServiceRoot.popupManager.confirmationModal) {
                ipcServiceRoot.popupManager.closeAllPopupsExcept(null);
                ipcServiceRoot.popupManager.confirmationModal.ask({
                    title: "Power Off",
                    message: "Are you sure you want to power off the system?",
                    icon: "system/power.svg",
                    confirmText: "Power Off",
                    cancelText: "Cancel",
                    isDanger: true,
                    onConfirm: () => {
                        var home = Quickshell.env("HOME") || "/home";
                        Quickshell.execDetached(["bash", home + "/.config/hypr/scripts/shutdown.sh"]);
                    }
                });
            }
        }
    }
}
