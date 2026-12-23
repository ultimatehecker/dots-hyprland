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

    spacing: Theme.statusSpacing
    height: Theme.barHeight

    component Caption: Text {
        height: Theme.statusHeight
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

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property var bat: UPower.displayDevice
    readonly property int pct: Math.round((bat?.percentage ?? 0) * 100)
    readonly property var sink: Pipewire.defaultAudioSink

    PwObjectTracker {
        objects: [root.sink]
    }

    readonly property var devices: Networking.devices.values
    readonly property bool wired: devices.some(
    	device => device.type === DeviceType.Wired && device.connected
    )

    readonly property var wlan: devices.find(
        device => device.type === DeviceType.Wifi && device.connected
    )

    readonly property var wifi: wlan?.networks.values.find(
        network => network.connected
    )

    property string cpu: ""
    property string ram: ""

    Process {
        id: stats
        command: ["sh", Quickshell.shellPath("Scripts/sys_stats.sh")]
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
        interval: 5000
        repeat: true
        onTriggered: stats.running = true
    }

    Pill {
        visible: root.panel.width >= 1450 && (root.cpu !== "" || root.ram !== "")
        spacing: 12

        Row {
            visible: root.cpu !== ""
            spacing: 5

            SymbolIcon {
                text: "thermostat"
                color: Theme.warm
            }

            Caption {
                text: root.cpu
                color: Theme.secondaryText
                font.weight: Font.Medium
            }
        }

        Row {
            visible: root.ram !== ""
            spacing: 5

            SymbolIcon {
                text: "memory"
                color: Theme.muted
            }

            Caption {
                text: root.ram
                color: Theme.secondaryText
                font.weight: Font.Medium
            }
        }
    }

    Pill {
        spacing: 10

        Row {
            visible: root.panel.width >= 900 && !!root.bat?.isPresent
            spacing: 5

            SymbolIcon {
                color: root.pct <= 15 ? Theme.low : Theme.text
                text: {
                    if (root.bat?.state === UPowerDeviceState.Charging) return "battery_charging_full"
                    if (root.pct >= 95) return "battery_full"

                    const level = Math.min(6, Math.floor(root.pct * 7 / 100))

                    return "battery_" + level + "_bar"
                }
            }

            Caption {
                text: root.pct + "%"
                color: Theme.muted
            }
        }

        SymbolIcon {
            text: "notifications"
            color: Theme.text

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: Quickshell.execDetached(["swaync-client", "-t"])
            }

            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: Quickshell.execDetached(["swaync-client", "-d"])
            }
        }
    }

    Pill {
        spacing: 8
        horizontalPadding: 12

        Caption {
            text: Qt.formatTime(clock.date, "h:mm AP")
            font.weight: Font.Medium
            color: Theme.text
        }

        Rectangle {
            visible: root.panel.width >= 1050
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: 3
            radius: 1.5
            color: Theme.separator
        }

        Caption {
            visible: root.panel.width >= 1050
            text: Qt.formatDate(clock.date, "ddd d")
            color: Theme.muted
            font.weight: Font.Medium
        }
    }

    Pill {
        visible: tray.count > 0
        spacing: 8
        horizontalPadding: 10

        Repeater {
            id: tray
            model: root.panel.width >= 1250 ? SystemTray.items.values.slice(0, 4) : []

            Item {
                id: trayItem

                required property var modelData

                width: 20
                height: Theme.statusHeight

                Image {
                    anchors.centerIn: parent
                    width: 18
                    height: 18
                    source: trayItem.modelData.icon
                    sourceSize: Qt.size(36, 36)
                    opacity: trayHover.hovered ? 1 : 0.8

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 120
                        }
                    }
                }

                function showMenu() {
                    if (!modelData.hasMenu) return

                    const position = mapToItem(null, 0, height)

                    modelData.display(root.panel, Math.round(position.x), Math.round(position.y))
                }

                HoverHandler {
                    id: trayHover
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: {
                        if (trayItem.modelData.onlyMenu) {
                            trayItem.showMenu()
                        } else {
                            trayItem.modelData.activate()
                        }
                    }
                }

                TapHandler {
                    acceptedButtons: Qt.RightButton
                    onTapped: trayItem.showMenu()
                }
            }
        }
    }

    Pill {
        spacing: 8
        horizontalPadding: 10

        SymbolIcon {
            color: Theme.text
            text: {
                if (root.wired) return "lan"
                if (!root.wifi) return "wifi_off"

                const strength = root.wifi.signalStrength

                if (strength >= 0.66) return "wifi"
                if (strength >= 0.33) return "wifi_2_bar"

                return "wifi_1_bar"
            }
        }

        SymbolIcon {
            readonly property bool connected: !!Bluetooth.defaultAdapter?.enabled

            text: connected ? "bluetooth" : "bluetooth_disabled"
            color: connected ? Theme.text : Theme.muted
        }

        SymbolIcon {
            readonly property var output: root.sink?.audio

            color: Theme.text
            text: {
                if (!output || output.muted || output.volume === 0) return "volume_off"
                if (output.volume < 0.5) return "volume_down"

                return "volume_up"
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: {
                    if (output) output.muted = !output.muted
                }
            }

            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: Quickshell.execDetached(["pavucontrol"])
            }

            WheelHandler {
                onWheel: event => {
                    if (!output) return

                    const change = Math.sign(event.angleDelta.y) * 0.05

                    output.volume = Math.max(0, Math.min(1, output.volume + change))
                }
            }
		}

		SymbolIcon {
			text: "power_settings_new"
			font.pixelSize: Theme.iconSize - 4
			color: powerHover.hovered ? Theme.low : Theme.text

			Behavior on color {
				ColorAnimation {
					duration: 150
				}
			}

			HoverHandler {
				id: powerHover
				cursorShape: Qt.PointingHandCursor
			}

			TapHandler {
				onTapped: Quickshell.execDetached(["wlogout"])
			}
		}
    }
} 
