import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: ipcServiceRoot

    property var popupManager: null
    property var statusBar: null
    property var theme: null
    property var shellState: null
    property var recordingService: null

    property var brightnessWriter: Process {
        id: writer
        property int pending: 0

        function flush() {
            if (running || !pending) return;
            const amount = Math.min(100, Math.abs(pending) * 5);
            command = ["brightnessctl", "-m", "-e4", "-n2", "set", amount + (pending > 0 ? "%+" : "%-")];
            pending = 0;
            running = true;
        }

        stdout: SplitParser {
            onRead: line => {
                const percent = parseInt(line.split(",")[3], 10);
                if (Number.isFinite(percent)) ipcServiceRoot.popupManager?.osdPopup?.showBrightness(percent);
            }
        }

        onExited: Qt.callLater(writer.flush)
    }

    property var handler: IpcHandler {
        target: "shell"

        function reloadShell(): void {
            Qt.callLater(() => Quickshell.reload(true));
        }

        function toggleLauncher(): void {
            toggleDashboard();
        }

        function toggleOverview(mode: string): void {
            ipcServiceRoot.popupManager?.toggleOverview(mode);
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

        function clearClipboard(): void {
            ipcServiceRoot.popupManager?.clipboardService?.wipe();
        }

        function brightness(direction: string): void {
            writer.pending += direction === "up" ? 1 : -1;
            writer.flush();
        }

        function media(action: string): void {
            const player = ipcServiceRoot.popupManager?.mediaService;
            if (action === "next") player?.next();
            else if (action === "previous") player?.previous();
            else if (action === "toggle") player?.playPause();
        }

        function toggleClipboard(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.clipboardLoader);
            }
        }

        function toggleClipboardSensitive(): void {
            ipcServiceRoot.popupManager?.clipboardService?.toggleSensitiveMode();
        }

        function toggleCaffeine(): void {
            ipcServiceRoot.shellState?.toggleCaffeine();
        }

        function toggleGamingMode(): void {
            ipcServiceRoot.shellState?.toggleGamingMode();
        }

        function toggleRecording(): void {
            ipcServiceRoot.recordingService?.toggleRecording();
        }

        function toggleEmoji(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.emojiLoader);
            }
        }

        function toggleWallpaperSelector(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.wallpaperSelectorLoader);
            }
        }

        function toggleBar(): void {
            if (ipcServiceRoot.statusBar) {
                ipcServiceRoot.statusBar.userHidden = !ipcServiceRoot.statusBar.userHidden;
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

        function toggleKeybinds(): void {
            if (ipcServiceRoot.popupManager) {
                ipcServiceRoot.popupManager.toggleLoaderActive(ipcServiceRoot.popupManager.keybindsLoader);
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

        function switchWindow(offset: int): void {
            ipcServiceRoot.popupManager?.switchWindow(offset);
        }

        function switchNow(offset: int): void {
            ipcServiceRoot.popupManager?.altTab?.switchNow(offset);
        }

        function closeAltTab(): void {
            if (ipcServiceRoot.popupManager && ipcServiceRoot.popupManager.altTab) {
                ipcServiceRoot.popupManager.altTab.selectAndClose();
            }
        }

        function reloadTheme(): void {
            ipcServiceRoot.theme?.reloadColors();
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
                        Quickshell.execDetached([shellConfig.homeDir + "/.config/hypr/scripts/shutdown.sh"]);
                    }
                });
            }
        }
    }
}
