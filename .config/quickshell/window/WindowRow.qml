import QtQuick
import QtQuick.Layouts
import ".." as Root

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property string trailingText: ""

    property bool showLock: false
    property bool showCheck: false
    property bool highlighted: false
    property bool clickable: true

    property color iconColor: Root.Theme.textMuted

    signal clicked()

    implicitHeight: 58
    radius: 14

    color: root.highlighted
        ? Root.Theme.surfaceHover
        : mouse.containsMouse && root.clickable
            ? Root.Theme.surface
            : "transparent"

    border.width: root.highlighted ? 1 : 0
    border.color: root.highlighted ? Root.Theme.border : "transparent"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 11
        anchors.rightMargin: 11
        spacing: 11

        Text {
            text: root.icon
            color: root.iconColor
            font.family: Root.Theme.fontFamily
            font.pixelSize: 19
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                text: root.title
                color: Root.Theme.text
                font.family: Root.Theme.fontFamily
                font.pixelSize: 13
                font.weight: root.highlighted ? Font.DemiBold : Font.Medium
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                visible: root.subtitle !== ""
                text: root.subtitle
                color: Root.Theme.textMuted
                font.family: Root.Theme.fontFamily
                font.pixelSize: 10
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        Text {
            visible: root.showLock
            text: "󰌾"
            color: Root.Theme.textMuted
            font.family: Root.Theme.fontFamily
            font.pixelSize: 12
        }

        Text {
            visible: root.trailingText !== ""
            text: root.trailingText
            color: Root.Theme.textMuted
            font.family: Root.Theme.fontFamily
            font.pixelSize: 11
        }

        Text {
            visible: root.showCheck
            text: "󰄬"
            color: Root.Theme.text
            font.family: Root.Theme.fontFamily
            font.pixelSize: 14
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.clickable
        hoverEnabled: true
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }
}
