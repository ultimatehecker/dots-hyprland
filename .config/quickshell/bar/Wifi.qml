import Quickshell.Networking
import QtQuick
import ".." as Root

BarItem {
    id: root

    required property var windowController

    readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var connectedNetwork: wifiDevice
        ? (wifiDevice.networks.values.find(n => n.connected) ?? null)
        : null

    function signalIcon(strength) {
        if (!Networking.wifiEnabled) return "󰤭"
        if (!root.connectedNetwork) return "󰤯"
        if (strength >= 0.80) return "󰤨"
        if (strength >= 0.60) return "󰤥"
        if (strength >= 0.40) return "󰤢"
        if (strength >= 0.20) return "󰤟"
        return "󰤯"
    }

    icon: root.signalIcon(root.connectedNetwork ? root.connectedNetwork.signalStrength : 0)
    iconColor: Root.Theme.wifi
    label: {
        if (!Networking.wifiEnabled) return "Wi-Fi Off"
        if (root.connectedNetwork) return root.connectedNetwork.name
        return "Disconnected"
    }
    maxLabelWidth: 145

    onClicked: root.windowController.toggle("wifi")
}
