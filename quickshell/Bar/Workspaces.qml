import QtQuick

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

ListView {
    id: strip

    readonly property int cell: Theme.workspaceWidth + Theme.workspaceSpacing

    height: Theme.barHeight
    orientation: ListView.Horizontal
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    model: Hyprland.workspaces.values.filter(workspace => workspace.id > 0).sort((a, b) => a.id - b.id)
    currentIndex: model.findIndex(workspace => workspace.focused)

    function reveal() {
        if (currentIndex >= 0 && width > 0) {
            positionViewAtIndex(currentIndex, ListView.Contain)
        }
    }

    onWidthChanged: Qt.callLater(reveal)
    onCurrentIndexChanged: Qt.callLater(reveal)
    delegate: Item {
        id: ws

        required property var modelData

        width: strip.cell
        height: strip.height

        readonly property bool active: modelData.focused
        readonly property int workspaceId: modelData.id

        readonly property var window: modelData.toplevels.values[0]
        readonly property string application: window?.wayland?.appId || window?.lastIpcObject?.class || ""
        readonly property string applicationIcon: application ? DesktopEntries.heuristicLookup(application)?.icon || "" : ""
        readonly property bool useIcons: Theme.workspaceStyle === "icons"
        readonly property bool useLetters: Theme.workspaceStyle === "letters"

        Rectangle {
            anchors.centerIn: parent
            width: ws.active ? Theme.workspaceActiveWidth : Theme.workspaceWidth
            height: Theme.workspaceHeight
            radius: height / 2
            color: ws.active ? Theme.accent : hover.hovered ? Theme.hover : Theme.pill

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }

            Behavior on width {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            Image {
                id: applicationImage
                anchors.centerIn: parent
                width: 18
                height: 18
                sourceSize: Qt.size(36, 36)
                visible: ws.useIcons && !ws.active && status === Image.Ready
                source: {
                    if (!ws.useIcons || !ws.applicationIcon) return ""
                    if (ws.applicationIcon.startsWith("/")) return "file://" + ws.applicationIcon

                    return Quickshell.iconPath(ws.applicationIcon, true)
                }
            }

            Text {
                anchors.centerIn: parent
                visible: !ws.active && !applicationImage.visible
                text: ws.useLetters && ws.workspaceId <= 10 ? String.fromCharCode(64 + ws.workspaceId) : String(ws.workspaceId)
                font.family: Theme.font
                font.pixelSize: 14
                font.weight: Font.Medium
                color: Theme.text
            }
        }

        HoverHandler {
            id: hover
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            onTapped: ws.modelData.activate()
        }
    }
}
