import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import ".." as Root

WindowFrame {
    id: root

    required property var host

    title: "Power"
    subtitle: "Session and system controls"
    implicitHeight: 250

    onCloseRequested: root.host.close()

    function run(command) {
        action.command = ["sh", "-c", command]
        action.running = true
        root.host.close()
    }

    Process {
        id: action
    }

    GridLayout {
        anchors.fill: parent
        columns: 3
        rowSpacing: 8
        columnSpacing: 8

        Repeater {
            model: [
                { icon: "󰌾", name: "Lock", command: "hyprlock" },
                { icon: "󰤄", name: "Suspend", command: "systemctl suspend" },
                { icon: "󰍃", name: "Logout", command: "hyprctl dispatch exit" },
                { icon: "󰜉", name: "Reboot", command: "systemctl reboot" },
                { icon: "", name: "Shutdown", command: "systemctl poweroff" }
            ]

            Rectangle {
                required property var modelData

                Layout.fillWidth: true
                Layout.preferredHeight: 72
                radius: 8
                color: powerMouse.containsMouse ? Root.Theme.surfaceHover : Root.Theme.surface

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: modelData.icon
                        color: modelData.name === "Shutdown" ? Root.Theme.redHover : Root.Theme.text
                        font.family: Root.Theme.fontFamily
                        font.pixelSize: 20
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: modelData.name
                        color: Root.Theme.textMuted
                        font.family: Root.Theme.fontFamily
                        font.pixelSize: 11
                    }
                }

                MouseArea {
                    id: powerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.run(modelData.command)
                }
            }
        }
    }
}
