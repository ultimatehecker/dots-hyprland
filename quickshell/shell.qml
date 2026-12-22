import QtQuick
import Quickshell

import "Bar"

ShellRoot {
    PanelWindow {
        id: bar

        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: Theme.barHeight
        exclusiveZone: Theme.barHeight

        color: Theme.background

        // --------------------------------------------------
        // Left - Application launcher
        // --------------------------------------------------

        Text {
            width: 42
            height: parent.height

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            font.family: "Symbols Nerd Font Mono"
            font.pixelSize: 21

            text: "\uf303"

            color: hover.hovered
                ? Theme.accent
                : Theme.muted

            HoverHandler {
                id: hover

                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: Quickshell.execDetached([
                    "rofi",
                    "-show",
                    "drun"
                ])
            }
        }

        // --------------------------------------------------
        // Center - Workspaces
        // --------------------------------------------------

        Workspaces {
            id: spaces

            anchors.centerIn: parent

            readonly property real available:
                bar.width - 2 * (status.width + 26)

            width: cell * Math.max(0, Math.min(count, Math.floor(available / cell)))
        }

        Status {
            id: status
            anchors.right: parent.right
            anchors.rightMargin: 13
            anchors.verticalCenter: parent.verticalCenter
            panel: bar
        }
    }
}
