import QtQuick
import QtQuick.Layouts
import ".." as Root

Rectangle {
    id: root

    property string icon: ""
    property string text: ""

    property bool checked: false

    property color accentColor: Root.Theme.red

    signal clicked()

    implicitWidth: content.implicitWidth + 20
    implicitHeight: 28

    radius: height / 2
    opacity: root.enabled ? 1.0 : 0.45

    color: root.checked
        ? Qt.rgba(
            root.accentColor.r,
            root.accentColor.g,
            root.accentColor.b,
            0.18
        )
        : mouse.containsMouse
            ? Root.Theme.surfaceHover
            : Root.Theme.surface

    border.width: 1

    border.color: root.checked
        ? root.accentColor
        : Root.Theme.border

    RowLayout {
        id: content

        anchors.centerIn: parent

        spacing: 6

        Text {
            visible: root.icon !== ""

            text: root.icon

            color: root.checked
                ? root.accentColor
                : Root.Theme.textMuted

            font.family: Root.Theme.fontFamily
            font.pixelSize: 13
        }

        Text {
            visible: root.text !== ""
            text: root.text

            color: root.checked
                ? Root.Theme.text
                : Root.Theme.textMuted

            font.family: Root.Theme.fontFamily
            font.pixelSize: 11

            font.bold: root.checked
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        enabled: root.enabled

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked:
            root.clicked()
    }
}