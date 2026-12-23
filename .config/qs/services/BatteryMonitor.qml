import QtQuick
import "../design"
import Quickshell
import Quickshell.Services.UPower
import "../core/BatteryLogic.js" as BatteryLogic

QtObject {
    id: batteryMonitor

    property var settingsService: null
    property var shellState: null
    property var toastPopup: null
    property var monitorState: BatteryLogic.createState()

    readonly property var laptopBatteries: {
        const list = UPower.devices ? UPower.devices.values : []
        const result = []
        for (let i = 0; i < list.length; i++) {
            const dev = list[i]
            if (dev && dev.ready && dev.isLaptopBattery)
                result.push(dev)
        }
        return result
    }

    readonly property bool hasBattery: {
        if (laptopBatteries.length > 0)
            return true
        const disp = UPower.displayDevice
        return Boolean(disp && disp.ready && disp.isLaptopBattery)
    }

    readonly property real aggregatePercent: {
        if (!hasBattery)
            return -1
        if (laptopBatteries.length > 1) {
            let energy = 0
            let capacity = 0
            for (let i = 0; i < laptopBatteries.length; i++) {
                const b = laptopBatteries[i]
                if (b.energyCapacity > 0) {
                    energy += b.energy
                    capacity += b.energyCapacity
                }
            }
            if (capacity > 0)
                return (energy / capacity) * 100
            let sum = 0
            for (let j = 0; j < laptopBatteries.length; j++) {
                sum += BatteryLogic.normalizePercent(laptopBatteries[j].percentage)
            }
            return sum / laptopBatteries.length
        }
        const source = laptopBatteries.length === 1 ? laptopBatteries[0] : UPower.displayDevice
        return source ? BatteryLogic.normalizePercent(source.percentage) : -1
    }

    readonly property bool isDischarging: {
        if (!hasBattery)
            return false
        if (laptopBatteries.length > 0) {
            let anyCharging = false
            let anyDischarging = false
            for (let i = 0; i < laptopBatteries.length; i++) {
                const st = laptopBatteries[i].state
                if (st === UPowerDeviceState.Charging)
                    anyCharging = true
                if (st === UPowerDeviceState.Discharging)
                    anyDischarging = true
            }
            return anyDischarging && !anyCharging
        }
        return UPower.displayDevice?.state === UPowerDeviceState.Discharging
    }

    function evaluateNow() {
        if (!hasBattery)
            return
        if (settingsService && settingsService.batteryNotifications === false)
            return
        const outcome = BatteryLogic.evaluate(monitorState, aggregatePercent, isDischarging)
        monitorState = outcome.state
        if (!outcome.alert || !toastPopup)
            return
        if (!outcome.alert.critical && shellState && shellState.effectiveDnd)
            return
        const pct = Math.round(aggregatePercent)
        toastPopup.showNotification({
            appName: "Battery",
            summary: outcome.alert.summary,
            body: outcome.alert.body,
            appIcon: UiIcons.getBatteryIcon(pct, false),
            urgency: outcome.alert.critical ? 2 : 1,
            isCritical: outcome.alert.critical,
            semanticRole: outcome.alert.critical ? "error" : "tertiary"
        })
    }

    onAggregatePercentChanged: evaluateNow()
    onIsDischargingChanged: evaluateNow()
}
