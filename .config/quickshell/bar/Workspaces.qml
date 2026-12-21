import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import ".." as Root

Rectangle {
    id: root

    implicitWidth: row.implicitWidth + 12
    implicitHeight: 30
    radius: 7
    color: "transparent"

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 1

        Repeater {
            model: 10

            Rectangle {
                required property int index

                readonly property int workspaceId: index + 1
                readonly property bool active: Hyprland.focusedWorkspace
                    && Hyprland.focusedWorkspace.id === workspaceId

                implicitWidth: 24
                implicitHeight: 26
                radius: 6
                color: active ? Root.Theme.surfaceHover : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: String.fromCharCode(65 + index)
                    color: active ? Root.Theme.redHover : Root.Theme.textMuted
                    font.family: Root.Theme.fontFamily
                    font.pixelSize: 12
                    font.bold: active
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Hyprland.dispatch("workspace " + workspaceId)
                }
            }
        }
    }
}
