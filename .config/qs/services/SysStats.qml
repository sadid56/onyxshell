import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.UPower

Item {
    id: sysStats

    property double cpuUsage: 0.0
    property double memUsage: 0.0
    property double swapUsage: 0.0
    property double memUsedMb: 0.0
    property double memTotalMb: 0.0
    property double swapUsedMb: 0.0
    property double swapTotalMb: 0.0
    property int batteryPercentage: (UPower.displayDevice && UPower.displayDevice.ready) ? Math.round(UPower.displayDevice.percentage * 100) : 100
    property bool batteryIsCharging: (UPower.displayDevice && UPower.displayDevice.ready) ? (UPower.displayDevice.state === UPowerDeviceState.Charging) : false

    property string networkDown: "0 B/s"
    property string networkUp: "0 B/s"

    readonly property var connectedDevice: Networking.devices.values.find(device =>
        device.connected && (device.type === DeviceType.Wifi || device.type === DeviceType.Wired))
    readonly property bool wired: connectedDevice?.type === DeviceType.Wired
    readonly property var accessPoint: connectedDevice && !wired
        ? connectedDevice.networks.values.find(network => network.connected) : null
    readonly property string networkSsid: wired ? "Ethernet"
        : accessPoint?.name || (connectedDevice ? "Connected" : "Disconnected")
    readonly property int wifiSignal: wired ? 100
        : accessPoint ? Math.round(accessPoint.signalStrength * 100) : -1

    property real prevCpuIdle: 0
    property real prevCpuTotal: 0
    property real prevNetRx: 0
    property real prevNetTx: 0
    property real prevNetTime: 0

    function formatSpeed(bytesPerSec) {
        if (bytesPerSec < 1024) {
            return Math.round(bytesPerSec) + " B/s";
        } else if (bytesPerSec < 1024 * 1024) {
            return (bytesPerSec / 1024.0).toFixed(1) + " KB/s";
        } else {
            return (bytesPerSec / (1024.0 * 1024.0)).toFixed(1) + " MB/s";
        }
    }

    FileView {
        id: meminfoFile
        path: "/proc/meminfo"
        onLoaded: {
            var txt = meminfoFile.text();
            var totalMatch = txt.match(/MemTotal:\s+(\d+)/);
            var availMatch = txt.match(/MemAvailable:\s+(\d+)/);
            var swapTotalMatch = txt.match(/SwapTotal:\s+(\d+)/);
            var swapFreeMatch = txt.match(/SwapFree:\s+(\d+)/);

            if (totalMatch && availMatch) {
                var total = parseFloat(totalMatch[1]);
                var avail = parseFloat(availMatch[1]);
                if (total > 0 && total >= avail) {
                    sysStats.memUsage = ((total - avail) / total) * 100.0;
                    sysStats.memUsedMb = (total - avail) / 1024.0;
                    sysStats.memTotalMb = total / 1024.0;
                }
            }
            if (swapTotalMatch && swapFreeMatch) {
                var sTotal = parseFloat(swapTotalMatch[1]);
                var sFree = parseFloat(swapFreeMatch[1]);
                if (sTotal > 0 && sTotal >= sFree) {
                    sysStats.swapUsage = ((sTotal - sFree) / sTotal) * 100.0;
                    sysStats.swapUsedMb = (sTotal - sFree) / 1024.0;
                    sysStats.swapTotalMb = sTotal / 1024.0;
                } else {
                    sysStats.swapUsage = 0.0;
                    sysStats.swapUsedMb = 0.0;
                    sysStats.swapTotalMb = 0.0;
                }
            }
        }
    }

    FileView {
        id: cpuStatFile
        path: "/proc/stat"
        onLoaded: {
            var txt = cpuStatFile.text();
            var line = txt.split("\n")[0];
            var parts = line.trim().split(/\s+/);
            if (parts.length >= 8) {
                var user = parseFloat(parts[1]);
                var nice = parseFloat(parts[2]);
                var system = parseFloat(parts[3]);
                var idle = parseFloat(parts[4]);
                var iowait = parseFloat(parts[5]);
                var irq = parseFloat(parts[6]);
                var softirq = parseFloat(parts[7]);
                var steal = parts[8] ? parseFloat(parts[8]) : 0;

                var totalIdle = idle + iowait;
                var total = user + nice + system + idle + iowait + irq + softirq + steal;

                if (sysStats.prevCpuTotal > 0) {
                    var diffTotal = total - sysStats.prevCpuTotal;
                    var diffIdle = totalIdle - sysStats.prevCpuIdle;
                    if (diffTotal > 0) {
                        sysStats.cpuUsage = Math.max(0, Math.min(100, (100.0 * (diffTotal - diffIdle) / diffTotal)));
                    }
                }
                sysStats.prevCpuIdle = totalIdle;
                sysStats.prevCpuTotal = total;
            }
        }
    }

    FileView {
        id: netDevFile
        path: "/proc/net/dev"
        onLoaded: {
            var txt = netDevFile.text();
            var lines = txt.split("\n");
            var rxBytes = 0;
            var txBytes = 0;
            for (var i = 2; i < lines.length; i++) {
                var line = lines[i].trim();
                if (!line) continue;
                var colonIdx = line.indexOf(":");
                if (colonIdx === -1) continue;
                var iface = line.substring(0, colonIdx).trim();
                if (iface === "lo") continue;
                var data = line.substring(colonIdx + 1).trim().split(/\s+/);
                if (data.length >= 9) {
                    rxBytes += parseFloat(data[0]);
                    txBytes += parseFloat(data[8]);
                }
            }
            var now = Date.now();
            if (sysStats.prevNetTime > 0) {
                var elapsed = (now - sysStats.prevNetTime) / 1000.0;
                if (elapsed > 0) {
                    var down = Math.max(0, (rxBytes - sysStats.prevNetRx) / elapsed);
                    var up = Math.max(0, (txBytes - sysStats.prevNetTx) / elapsed);
                    sysStats.networkDown = sysStats.formatSpeed(down);
                    sysStats.networkUp = sysStats.formatSpeed(up);
                }
            }
            sysStats.prevNetRx = rxBytes;
            sysStats.prevNetTx = txBytes;
            sysStats.prevNetTime = now;
        }
    }

    Timer {
        id: statsUpdateTimer
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            meminfoFile.reload();
            cpuStatFile.reload();
            netDevFile.reload();
        }
    }
}
