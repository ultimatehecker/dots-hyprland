import Quickshell.Bluetooth
import Quickshell.Networking

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import ".." as Root

WindowFrame {
    id: root

    required property var host

    property var selectedNetwork: null
    property var passwordNetwork: null
    property string statusMessage: ""

    property bool airplaneSnapshotValid: false
    property bool wifiBeforeAirplane: true
    property var bluetoothBeforeAirplane: ({})

    readonly property var wifiDevice: Networking.devices.values.find(
        function(device) {
            return device.type === DeviceType.Wifi
        }
    ) ?? null

    readonly property var connectedWifiNetworks: root.wifiDevice
        ? root.wifiDevice.networks.values.filter(
            function(network) {
                return network.connected
            }
        )
        : []

    readonly property var availableWifiNetworks: root.wifiDevice && Networking.wifiEnabled
        ? root.wifiDevice.networks.values
            .filter(function(network) {
                return !network.connected
            })
            .sort(function(a, b) {
                return b.signalStrength - a.signalStrength
            })
        : []

    readonly property var connectedWiredDevices: Networking.devices.values.filter(
        function(device) {
            return device.type === DeviceType.Wired
                && device.hasLink
                && device.connected
                && device.network !== null
        }
    )

    readonly property bool bluetoothOff:
        Bluetooth.adapters.values.length === 0
        || Bluetooth.adapters.values.every(
            function(adapter) {
                return !adapter.enabled
            }
        )

    readonly property bool airplaneMode:
        !Networking.wifiEnabled && root.bluetoothOff

    readonly property string primaryConnectionName: {
        if (root.connectedWifiNetworks.length > 0)
            return root.connectedWifiNetworks[0].name

        if (root.connectedWiredDevices.length > 0)
            return root.friendlyWiredName(root.connectedWiredDevices[0])

        return ""
    }

    title: "Wi-Fi"
    subtitle: ""
    implicitHeight: 570
    showBackButton: true
    showCloseButton: false

    onBackRequested: root.host.close()

    /*
     * The left side of the header follows the reference layout:
     * title -> active connection -> airplane mode.
     */
    headerLeadingActions: [
        ActionPill {
            visible: root.primaryConnectionName !== ""
            icon: "󰄬"
            text: root.primaryConnectionName
            checked: true
            accentColor: Root.Theme.textMuted
            onClicked: {
                if (root.connectedWifiNetworks.length > 0)
                    root.selectedNetwork = root.connectedWifiNetworks[0]
            }
        },

        ActionPill {
            icon: "󰀝"
            text: ""
            checked: root.airplaneMode
            accentColor: Root.Theme.red
            onClicked: root.setAirplaneMode(!root.airplaneMode)
        }
    ]

    /*
     * Refresh and Wi-Fi toggle stay pinned to the far right.
     */
    headerTrailingActions: [
        HeaderIconButton {
            icon: "󰑐"
            onClicked: root.refreshNetworks()
        },

        TogglePill {
            checked: Networking.wifiEnabled
            enabled: Networking.wifiHardwareEnabled && !root.airplaneMode
            activeColor: Root.Theme.red

            onToggled: function(checked) {
                Networking.wifiEnabled = checked

                if (root.wifiDevice)
                    root.wifiDevice.scannerEnabled = checked
            }
        }
    ]

    function setAirplaneMode(enabled) {
        if (enabled) {
            root.wifiBeforeAirplane = Networking.wifiEnabled

            const adapterStates = {}

            Bluetooth.adapters.values.forEach(
                function(adapter) {
                    adapterStates[adapter.adapterId] = adapter.enabled
                    adapter.enabled = false
                }
            )

            root.bluetoothBeforeAirplane = adapterStates
            root.airplaneSnapshotValid = true
            Networking.wifiEnabled = false
        } else {
            Networking.wifiEnabled = root.airplaneSnapshotValid
                ? root.wifiBeforeAirplane
                : true

            Bluetooth.adapters.values.forEach(
                function(adapter) {
                    if (
                        root.airplaneSnapshotValid
                        && root.bluetoothBeforeAirplane[adapter.adapterId] !== undefined
                    ) {
                        adapter.enabled = root.bluetoothBeforeAirplane[adapter.adapterId]
                    } else {
                        adapter.enabled = true
                    }
                }
            )

            root.airplaneSnapshotValid = false
        }
    }

    function refreshNetworks() {
        if (!root.wifiDevice || !Networking.wifiEnabled)
            return

        // WifiDevice exposes continuous scanning rather than a one-shot scan call.
        // Restarting the scanner forces NetworkManager to refresh the visible list.
        root.wifiDevice.scannerEnabled = false
        Qt.callLater(function() {
            if (root.wifiDevice && Networking.wifiEnabled)
                root.wifiDevice.scannerEnabled = true
        })
    }

    function usesPsk(network) {
        return network.security === WifiSecurityType.WpaPsk
            || network.security === WifiSecurityType.Wpa2Psk
            || network.security === WifiSecurityType.Sae
    }

    function securityLabel(network) {
        switch (network.security) {
        case WifiSecurityType.Open:
            return "Open"
        case WifiSecurityType.StaticWep:
        case WifiSecurityType.DynamicWep:
            return "WEP"
        case WifiSecurityType.WpaPsk:
            return "WPA"
        case WifiSecurityType.Wpa2Psk:
            return "WPA2"
        case WifiSecurityType.Sae:
            return "WPA3"
        case WifiSecurityType.WpaEap:
        case WifiSecurityType.Wpa2Eap:
        case WifiSecurityType.Wpa3SuiteB192:
            return "Enterprise"
        case WifiSecurityType.Owe:
            return "Enhanced Open"
        default:
            return "Secured"
        }
    }

    function signalIcon(strength) {
        if (strength >= 0.80) return "󰤨"
        if (strength >= 0.60) return "󰤥"
        if (strength >= 0.40) return "󰤢"
        if (strength >= 0.20) return "󰤟"
        return "󰤯"
    }

    function rangeLabel(strength) {
        const percent = Math.round(strength * 100)

        if (percent >= 85) return "Excellent"
        if (percent >= 70) return "Good"
        if (percent >= 45) return "Fair"
        if (percent >= 20) return "Weak"
        return "Very weak"
    }

    function wifiSubtitle(network, connected) {
        const percent = Math.round(network.signalStrength * 100)
        const range = "Range: " + root.rangeLabel(network.signalStrength)
            + " (" + percent + "%)"

        if (connected)
            return range + "  •  " + root.securityLabel(network)

        if (network.known)
            return "Saved  •  " + range

        return root.securityLabel(network) + "  •  " + range
    }

    function friendlyWiredName(device) {
        if (!device || !device.network)
            return device ? device.name : "Ethernet"

        const name = device.network.name || ""

        if (name === "" || /^Wired connection [0-9]+$/i.test(name))
            return device.name

        return name
    }

    function wiredSubtitle(device) {
        const speed = device.linkSpeed > 0
            ? "  •  " + device.linkSpeed + " Mbit/s"
            : ""

        return "Ethernet  •  " + device.name + speed
    }

    function tryConnect(network) {
        root.selectedNetwork = null
        root.passwordNetwork = null
        root.statusMessage = network.known ? "Connecting…" : ""
        network.connect()
    }

    function connectWithPassword(network, password) {
        if (!network || password.length === 0)
            return

        root.statusMessage = "Connecting…"
        network.connectWithPsk(password)
    }

    Component.onCompleted: {
        if (root.wifiDevice && Networking.wifiEnabled)
            root.wifiDevice.scannerEnabled = true
    }

    Component.onDestruction: {
        if (root.wifiDevice)
            root.wifiDevice.scannerEnabled = false
    }

    Connections {
        target: Networking

        function onWifiEnabledChanged() {
            if (root.wifiDevice)
                root.wifiDevice.scannerEnabled = Networking.wifiEnabled
        }
    }

    Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: content
            width: parent.width
            spacing: 5

            /*
             * Wired connections are first-class entries and remain visible
             * while airplane mode disables the wireless radios.
             */
            Repeater {
                model: root.connectedWiredDevices

                WindowRow {
                    required property var modelData

                    Layout.fillWidth: true
                    icon: "󰈀"
                    iconColor: Root.Theme.bluetooth
                    title: root.friendlyWiredName(modelData)
                    subtitle: root.wiredSubtitle(modelData)
                    showCheck: true
                    highlighted: true
                    clickable: false
                }
            }

            /*
             * Connected Wi-Fi networks are highlighted like the reference.
             * Clicking one expands its detail panel directly underneath.
             */
            Repeater {
                model: root.connectedWifiNetworks

                ColumnLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 7

                    WindowRow {
                        Layout.fillWidth: true
                        icon: root.signalIcon(modelData.signalStrength)
                        iconColor: Root.Theme.wifi
                        title: modelData.name
                        subtitle: root.wifiSubtitle(modelData, true)
                        showLock: modelData.security !== WifiSecurityType.Open
                        showCheck: true
                        highlighted: true

                        onClicked: {
                            root.passwordNetwork = null
                            root.statusMessage = ""
                            root.selectedNetwork = root.selectedNetwork === modelData
                                ? null
                                : modelData
                        }
                    }

                    Rectangle {
                        visible: root.selectedNetwork === modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: visible ? 154 : 0
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20
                        Layout.bottomMargin: visible ? 8 : 0

                        radius: 18
                        color: Root.Theme.surface
                        border.width: 1
                        border.color: Root.Theme.border

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 13
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Text {
                                    text: root.signalIcon(modelData.signalStrength)
                                    color: Root.Theme.text
                                    font.family: Root.Theme.fontFamily
                                    font.pixelSize: 19
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1

                                    Text {
                                        text: modelData.name
                                        color: Root.Theme.text
                                        font.family: Root.Theme.fontFamily
                                        font.pixelSize: 14
                                        font.weight: Font.DemiBold
                                    }

                                    Text {
                                        text: "Connected"
                                        color: Root.Theme.textMuted
                                        font.family: Root.Theme.fontFamily
                                        font.pixelSize: 10
                                    }
                                }

                                HeaderIconButton {
                                    icon: "󰅖"
                                    onClicked: root.selectedNetwork = null
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 7

                                Text {
                                    text: "󰅂"
                                    color: Root.Theme.textMuted
                                    font.family: Root.Theme.fontFamily
                                    font.pixelSize: 12
                                }

                                Text {
                                    text: "Advanced Options"
                                    color: Root.Theme.text
                                    font.family: Root.Theme.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.Medium
                                }

                                Item { Layout.fillWidth: true }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Item { Layout.fillWidth: true }

                                ActionPill {
                                    text: "Cancel"
                                    onClicked: root.selectedNetwork = null
                                }

                                ActionPill {
                                    icon: "󰐕"
                                    text: "Share QR"
                                    enabled: false
                                }

                                ActionPill {
                                    text: "Disconnect"
                                    checked: true
                                    accentColor: Root.Theme.red
                                    onClicked: {
                                        modelData.disconnect()
                                        root.selectedNetwork = null
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                visible: root.connectedWiredDevices.length > 0
                    || root.connectedWifiNetworks.length > 0
                Layout.fillWidth: true
                Layout.topMargin: 3
                Layout.bottomMargin: 3
                implicitHeight: 1
                color: Root.Theme.border
            }

            Text {
                visible: root.airplaneMode
                text: "Airplane mode is on. Ethernet connections remain available."
                color: Root.Theme.textMuted
                font.family: Root.Theme.fontFamily
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                Layout.topMargin: 8
                Layout.bottomMargin: 8
            }

            Text {
                visible: !root.airplaneMode && root.wifiDevice === null
                text: "No Wi-Fi adapter was found."
                color: Root.Theme.textMuted
                font.family: Root.Theme.fontFamily
                font.pixelSize: 11
                Layout.topMargin: 8
            }

            Text {
                visible: !root.airplaneMode
                    && root.wifiDevice !== null
                    && !Networking.wifiEnabled
                text: "Wi-Fi is off. Use the switch above to enable it."
                color: Root.Theme.textMuted
                font.family: Root.Theme.fontFamily
                font.pixelSize: 11
                Layout.topMargin: 8
            }

            /*
             * Available networks are intentionally flat rows. Only hover or
             * selection adds a surface, matching the reference's hierarchy.
             */
            Repeater {
                model: root.availableWifiNetworks

                ColumnLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 7

                    WindowRow {
                        Layout.fillWidth: true
                        icon: root.signalIcon(modelData.signalStrength)
                        iconColor: Root.Theme.wifi
                        title: modelData.name
                        subtitle: root.wifiSubtitle(modelData, false)
                        showLock: modelData.security !== WifiSecurityType.Open
                        highlighted: root.passwordNetwork === modelData

                        onClicked: root.tryConnect(modelData)
                    }

                    Rectangle {
                        visible: root.passwordNetwork === modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: visible ? 130 : 0
                        Layout.leftMargin: 20
                        Layout.rightMargin: 20
                        Layout.bottomMargin: visible ? 8 : 0

                        radius: 18
                        color: Root.Theme.surface
                        border.width: 1
                        border.color: Root.Theme.border

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 13
                            spacing: 9

                            Text {
                                text: modelData.name
                                color: Root.Theme.text
                                font.family: Root.Theme.fontFamily
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }

                            TextField {
                                id: passwordField
                                Layout.fillWidth: true
                                implicitHeight: 34
                                placeholderText: "Password"
                                echoMode: TextInput.Password
                                selectByMouse: true

                                color: Root.Theme.text
                                placeholderTextColor: Root.Theme.textMuted
                                font.family: Root.Theme.fontFamily
                                font.pixelSize: 11

                                onAccepted: root.connectWithPassword(modelData, text)

                                background: Rectangle {
                                    radius: height / 2
                                    color: Root.Theme.popupBackground
                                    border.width: 1
                                    border.color: passwordField.activeFocus
                                        ? Root.Theme.red
                                        : Root.Theme.border
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    text: root.statusMessage
                                    color: root.statusMessage.startsWith("Authentication failed")
                                        || root.statusMessage.startsWith("Connection failed")
                                        ? Root.Theme.redHover
                                        : Root.Theme.textMuted
                                    font.family: Root.Theme.fontFamily
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                ActionPill {
                                    text: "Cancel"
                                    onClicked: {
                                        root.passwordNetwork = null
                                        root.statusMessage = ""
                                        passwordField.text = ""
                                    }
                                }

                                ActionPill {
                                    text: "Connect"
                                    checked: true
                                    accentColor: Root.Theme.red
                                    onClicked: root.connectWithPassword(modelData, passwordField.text)
                                }
                            }
                        }
                    }

                    Connections {
                        target: modelData

                        function onConnectionFailed(reason) {
                            if (
                                (
                                    reason === ConnectionFailReason.NoSecrets
                                    || reason === ConnectionFailReason.WifiAuthTimeout
                                )
                                && root.usesPsk(modelData)
                            ) {
                                root.passwordNetwork = modelData
                                root.selectedNetwork = null
                                root.statusMessage = reason === ConnectionFailReason.WifiAuthTimeout
                                    ? "Authentication failed. Try again."
                                    : "Password required"
                                return
                            }

                            root.passwordNetwork = modelData
                            root.selectedNetwork = null
                            root.statusMessage = "Connection failed: "
                                + ConnectionFailReason.toString(reason)
                        }

                        function onConnectedChanged() {
                            if (modelData.connected) {
                                root.passwordNetwork = null
                                root.selectedNetwork = modelData
                                root.statusMessage = ""
                            }
                        }
                    }
                }
            }
        }
    }
}
