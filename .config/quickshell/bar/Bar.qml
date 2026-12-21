import Quickshell
import QtQuick
import QtQuick.Layouts
import ".." as Root

PanelWindow {
    id: root

    required property var windowController

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: Root.Theme.barTopMargin
    }

    implicitHeight: Root.Theme.barHeight
    color: "transparent"

    Rectangle {
        id: background
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(parent.width * Root.Theme.barWidthRatio, Root.Theme.barMaxWidth)
        height: Root.Theme.barHeight
        radius: Root.Theme.barRadius
        color: Root.Theme.barBackground
        border.width: 1
        border.color: Root.Theme.border

        RowLayout {
            id: left
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Media {}
            Separator {}
            CurrentWindow {}
        }

        Workspaces {
            anchors.centerIn: parent
        }

        RowLayout {
            id: right
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Notifications {}
            Wifi {
                windowController: root.windowController
            }

            Bluetooth {
                windowController: root.windowController
            }

            Audio {
                windowController: root.windowController
            }

            Battery {
                windowController: root.windowController
            }

            Time {}
            Power {
                windowController: root.windowController
            }
        }
    }
}
