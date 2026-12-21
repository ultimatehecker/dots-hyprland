import Quickshell.Services.UPower
import QtQuick
import ".." as Root

BarItem {
    id: root

    required property var windowController

    readonly property var batteryDevice: UPower.displayDevice
    readonly property int percentage: {
        if (!batteryDevice || !batteryDevice.ready) return 0
        const p = batteryDevice.percentage
        return Math.max(0, Math.min(100, Math.round(p <= 1 ? p * 100 : p)))
    }
    readonly property bool charging: batteryDevice
        && (batteryDevice.state === UPowerDeviceState.Charging
            || batteryDevice.state === UPowerDeviceState.PendingCharge
            || batteryDevice.state === UPowerDeviceState.FullyCharged)

    readonly property var dischargeIcons: [
        "󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾",
        "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"
    ]

    readonly property var chargeIcons: [
        "󰢟", "󰢜", "󰂆", "󰂇", "󰂈", "󰢝",
        "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"
    ]

    function batteryIcon() {
        const index = Math.max(0, Math.min(10, Math.round(root.percentage / 10)))
        return root.charging ? root.chargeIcons[index] : root.dischargeIcons[index]
    }

    icon: root.batteryIcon()
    iconColor: root.percentage <= 15 ? Root.Theme.redHover : Root.Theme.battery
    label: root.percentage + "%"

    onClicked: root.windowController.toggle("battery")
}
