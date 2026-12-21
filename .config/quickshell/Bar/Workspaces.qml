import QtQuick

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

ListView {
    id: strip

    readonly property int cell: 36

    height: Theme.barHeight

    orientation: ListView.Horizontal

    clip: true

    boundsBehavior: Flickable.StopAtBounds

    highlightMoveDuration: 130

    model: Hyprland.workspaces.values
        .filter(workspace => workspace.id > 0)
        .sort((a, b) => a.id - b.id)

    currentIndex: model.findIndex(
        workspace => workspace.focused
    )

    function reveal() {
        if (currentIndex >= 0 && width > 0) {
            positionViewAtIndex(
                currentIndex,
                ListView.Contain
            )
        }
    }

    onWidthChanged: Qt.callLater(reveal)

    onCurrentIndexChanged: Qt.callLater(reveal)

    delegate: Item {
        id: ws

        required property var modelData

        width: strip.cell
        height: strip.height

        readonly property bool active:
            modelData.focused

        readonly property var win:
            modelData.toplevels.values[0]

        readonly property string app:
            win?.wayland?.appId
            || win?.lastIpcObject?.class
            || ""

        readonly property string icon:
            app
                ? DesktopEntries.heuristicLookup(app)?.icon || ""
                : ""

        Rectangle {
            anchors.centerIn: parent

            width: ws.active ? 27 : 32
            height: 19

            radius: height / 2

            color: ws.active
                ? Theme.accent
                : hover.hovered
                    ? Theme.hover
                    : Theme.pill

            Behavior on color {
                ColorAnimation {
                    duration: 120
                }
            }

            Behavior on width {
                NumberAnimation {
                    duration: 120
                }
            }

            // Application icon

            Image {
                id: logo

                anchors.centerIn: parent

                width: 14
                height: 14

                sourceSize: Qt.size(28, 28)

                source: !ws.icon
                    ? ""
                    : ws.icon.startsWith("/")
                        ? "file://" + ws.icon
                        : Quickshell.iconPath(ws.icon, true)

                visible: !Theme.letters
                    && !ws.active
                    && status === Image.Ready
            }

            // Workspace letters or fallback identifier

            Text {
                anchors.centerIn: parent

                visible: Theme.letters
                    || (!ws.active && !logo.visible)

                text: Theme.letters && ws.modelData.id <= 10
                    ? String.fromCharCode(64 + ws.modelData.id)
                    : ws.modelData.id

                color: ws.active
                    ? Theme.background
                    : Theme.text

                font.family: Theme.font
                font.pixelSize: 11
                font.weight: Font.DemiBold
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
