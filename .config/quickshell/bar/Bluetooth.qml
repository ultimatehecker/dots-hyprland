import Quickshell.Bluetooth
import QtQuick
import ".." as Root

BarItem {
    id: root

    required property var windowController

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var connectedDevice: Bluetooth.devices.values.find(d => d.connected) ?? null

    icon: !root.adapter || !root.adapter.enabled ? "󰂲" : root.connectedDevice ? "󰂱" : "󰂯"
    iconColor: Root.Theme.bluetooth
    label: {
        if (!root.adapter) return "No Bluetooth"
        if (!root.adapter.enabled) return "Bluetooth Off"
        if (root.connectedDevice) return root.connectedDevice.name
        return ""
	}

    maxLabelWidth: 135
    onClicked: root.windowController.toggle("bluetooth")
}
