import QtQuick

import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Bluetooth

import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower

Row {
    id: root

    required property var panel

    spacing: 12

    height: Theme.barHeight

    // --------------------------------------------------
    // Shared text and icon styling
    // --------------------------------------------------

    component Caption: Text {
        height: Theme.barHeight

        verticalAlignment: Text.AlignVCenter

        font.family: Theme.font
        font.pixelSize: Theme.textSize

        color: Theme.text
    }

    component SymbolIcon: Caption {
        width: Theme.iconSize + 1

        horizontalAlignment: Text.AlignHCenter

        font.family: Theme.symbols
        font.pixelSize: Theme.iconSize

        font.features: ({
            "liga": 1
        })
    }

    // --------------------------------------------------
    // Clock
    // --------------------------------------------------

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    // --------------------------------------------------
    // Battery
    // --------------------------------------------------

    readonly property var bat:
        UPower.displayDevice

    readonly property int pct:
        Math.round((bat?.percentage ?? 0) * 100)

    // --------------------------------------------------
    // Audio
    // --------------------------------------------------

    readonly property var sink:
        Pipewire.defaultAudioSink

    PwObjectTracker {
        objects: [root.sink]
    }

    // --------------------------------------------------
    // Networking
    // --------------------------------------------------

    readonly property var devices:
        Networking.devices.values

    readonly property bool wired:
        devices.some(
            device =>
                device.type === DeviceType.Wired
                && device.connected
        )

    readonly property var wlan:
        devices.find(
            device =>
                device.type === DeviceType.Wifi
                && device.connected
        )

    readonly property var wifi:
        wlan?.networks.values.find(
            network => network.connected
        )

    // --------------------------------------------------
    // System statistics
    // --------------------------------------------------

    property string cpu: ""
    property string ram: ""

    Process {
        id: stats

        command: [
            "sh",
            Quickshell.shellPath("Bar/stats.sh")
        ]

        stdout: SplitParser {
            onRead: line => {
                const fields = line.split("|")

                root.cpu = fields[0]
                root.ram = fields[1] || ""
            }
        }
    }

    Timer {
        running: root.panel.width >= 1200

        triggeredOnStart: true

        interval: 10000

        repeat: true

        onTriggered: stats.running = true
    }

    // --------------------------------------------------
    // CPU temperature
    // --------------------------------------------------

    Row {
        visible: root.panel.width >= 1200
            && root.cpu !== ""

        spacing: 4

        SymbolIcon {
            text: "thermostat"

            color: Theme.warm
        }

        Caption {
            text: root.cpu

            color: Theme.muted
        }
    }

    // --------------------------------------------------
    // Memory utilization
    // --------------------------------------------------

    Row {
        visible: root.panel.width >= 1200
            && root.ram !== ""

        spacing: 4

        SymbolIcon {
            text: "memory"

            color: Theme.muted
        }

        Caption {
            text: root.ram

            color: Theme.muted
        }
    }

    // --------------------------------------------------
    // Battery
    // --------------------------------------------------

    Row {
        visible: !!root.bat?.isPresent

        spacing: 4

        SymbolIcon {
            color: root.pct <= 15
                ? Theme.low
                : Theme.text

            text: root.bat?.state === UPowerDeviceState.Charging
                ? "battery_charging_full"
                : root.pct >= 95
                    ? "battery_full"
                    : "battery_"
                        + Math.min(6, Math.floor(root.pct * 7 / 100))
                        + "_bar"
        }

        Caption {
            text: root.pct + "%"
        }
    }

    // --------------------------------------------------
    // Notifications
    // --------------------------------------------------

    SymbolIcon {
        text: "notifications"

        TapHandler {
            onTapped: Quickshell.execDetached([
                "swaync-client",
                "-t"
            ])
        }
    }

    // --------------------------------------------------
    // Time and date
    // --------------------------------------------------

    Caption {
        text: Qt.formatTime(clock.date, "h:mm AP")
    }

    Caption {
        visible: root.panel.width >= 900

        text: Qt.formatDate(clock.date, "ddd d")

        color: Theme.muted
    }

    // --------------------------------------------------
    // System tray
    // --------------------------------------------------

    Row {
        visible: tray.count > 0

        spacing: 8

        height: Theme.barHeight

        Repeater {
            id: tray

            model: root.panel.width >= 1050
                ? SystemTray.items.values.slice(0, 3)
                : []

            Image {
                required property var modelData

                anchors.verticalCenter: parent.verticalCenter

                width: 15
                height: 15

                source: modelData.icon

                sourceSize: Qt.size(30, 30)

                TapHandler {
                    onTapped: {
                        const item = parent.modelData

                        if (!item.onlyMenu) {
                            return item.activate()
                        }

                        const position = parent.mapToItem(
                            null,
                            0,
                            parent.height
                        )

                        item.display(
                            root.panel,
                            Math.round(position.x),
                            Math.round(position.y)
                        )
                    }
                }
            }
        }
    }

    // --------------------------------------------------
    // Network, Bluetooth and volume
    // --------------------------------------------------

    Row {
        spacing: 8

        // Network

        SymbolIcon {
            text: root.wired
                ? "lan"
                : !root.wifi
                    ? "wifi_off"
                    : root.wifi.signalStrength >= 0.66
                        ? "wifi"
                        : root.wifi.signalStrength >= 0.33
                            ? "wifi_2_bar"
                            : "wifi_1_bar"
        }

        // Bluetooth

        SymbolIcon {
            text: Bluetooth.defaultAdapter?.enabled
                ? "bluetooth"
                : "bluetooth_disabled"
        }

        // Volume

        SymbolIcon {
            readonly property var output:
                root.sink?.audio

            text: !output || output.muted || output.volume === 0
                ? "volume_off"
                : output.volume < 0.5
                    ? "volume_down"
                    : "volume_up"

            TapHandler {
                onTapped: {
                    if (output) {
                        output.muted = !output.muted
                    }
                }
            }
        }
    }
}
