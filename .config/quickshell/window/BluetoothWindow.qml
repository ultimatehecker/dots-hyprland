import Quickshell.Bluetooth
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".." as Root

WindowFrame {
    id: root

    required property var host

    readonly property var adapter: Bluetooth.defaultAdapter

    title: "Bluetooth"
    subtitle: root.adapter ? root.adapter.name : "No Bluetooth adapter"
    implicitHeight: 470

    onCloseRequested: root.host.close()

    Component.onCompleted: {
        if (root.adapter && root.adapter.enabled)
            root.adapter.discovering = true
    }

    Component.onDestruction: {
        if (root.adapter)
            root.adapter.discovering = false
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: root.adapter && root.adapter.enabled ? "Bluetooth enabled" : "Bluetooth disabled"
                color: Root.Theme.textMuted
                font.family: Root.Theme.fontFamily
                font.pixelSize: 12
                Layout.fillWidth: true
            }

            Switch {
                enabled: root.adapter !== null
                checked: root.adapter ? root.adapter.enabled : false
                onToggled: {
                    if (!root.adapter) return
                    root.adapter.enabled = checked
                    root.adapter.discovering = checked
                }
            }
        }

        ListView {
            id: deviceList
            visible: root.adapter && root.adapter.enabled
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 3
            model: root.adapter ? root.adapter.devices : null

            delegate: Rectangle {
                id: deviceRow
                required property var modelData

                width: deviceList.width
                height: 52
                radius: 8
                color: deviceMouse.containsMouse ? Root.Theme.surfaceHover : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 9
                    anchors.rightMargin: 9
                    spacing: 9

                    Text {
                        text: deviceRow.modelData.connected ? "󰂱" : "󰂯"
                        color: deviceRow.modelData.connected ? Root.Theme.bluetooth : Root.Theme.textMuted
                        font.family: Root.Theme.fontFamily
                        font.pixelSize: 17
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            text: deviceRow.modelData.name
                            color: Root.Theme.text
                            font.family: Root.Theme.fontFamily
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: deviceRow.modelData.connected
                                ? "Connected"
                                : deviceRow.modelData.pairing
                                    ? "Pairing…"
                                    : deviceRow.modelData.paired
                                        ? "Paired"
                                        : "Available"
                            color: Root.Theme.textMuted
                            font.family: Root.Theme.fontFamily
                            font.pixelSize: 10
                        }
                    }

                    Text {
                        visible: deviceRow.modelData.batteryAvailable
                        text: Math.round(deviceRow.modelData.battery * 100) + "%"
                        color: Root.Theme.battery
                        font.family: Root.Theme.fontFamily
                        font.pixelSize: 11
                    }
                }

                MouseArea {
                    id: deviceMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (deviceRow.modelData.connected) {
                            deviceRow.modelData.disconnect()
                        } else if (deviceRow.modelData.paired) {
                            deviceRow.modelData.connect()
                        } else {
                            deviceRow.modelData.pair()
                        }
                    }
                }
            }
        }

        Text {
            visible: root.adapter === null
            text: "No Bluetooth adapter was found."
            color: Root.Theme.textMuted
            font.family: Root.Theme.fontFamily
            font.pixelSize: 12
            Layout.alignment: Qt.AlignHCenter
        }

        Text {
            visible: root.adapter && root.adapter.enabled && root.adapter.discovering
            text: "Scanning for devices…"
            color: Root.Theme.textMuted
            font.family: Root.Theme.fontFamily
            font.pixelSize: 10
            Layout.alignment: Qt.AlignHCenter
        }
    }
}
