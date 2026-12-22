import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic as Controls

import "../Common"

Controls.AbstractButton {
    id: tile

    required property string symbol
    property string detail: ""
    property bool active: false
    property bool solid: false
    readonly property bool bright: active && solid

    hoverEnabled: true
    implicitHeight: 52
    implicitWidth: 190

    Accessible.name: text + " " + detail

    background: Rectangle {
        radius: height / 2
        color: tile.bright ? Theme.accent : tile.hovered || tile.visualFocus ? Theme.hover : Theme.surface
        opacity: tile.down ? 0.78 : 1
    }

    contentItem: RowLayout {
        spacing: 9

        Rectangle {
            Layout.leftMargin: 6

            implicitWidth: 40
            implicitHeight: 40
            radius: 20
            color: tile.active && !tile.solid ? Theme.accent : "transparent"

            Icon {
                anchors.centerIn: parent
                name: tile.symbol
                ink: tile.active ? Theme.onAccent : Theme.muted
            }
        }

        ColumnLayout {
            spacing: 1

            Layout.fillWidth: true
            Layout.rightMargin: 13

            Label {
                Layout.fillWidth: true

                text: tile.text
                color: tile.bright ? Theme.onAccent : Theme.text
                font.weight: Font.Medium
            }

            Label {
                Layout.fillWidth: true

                visible: text !== ""
                text: tile.detail
                color: tile.bright ? Theme.onAccent : Theme.muted
                font.pixelSize: Theme.unit - 1
            }
        }
    }
}
