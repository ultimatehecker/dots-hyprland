import QtQuick
import ".." as Root

Rectangle {
    id: root

    property string icon: ""
    property string tooltipText: ""
    property bool active: false
    property color activeColor: Root.Theme.red

    signal clicked()

    implicitWidth: 30
    implicitHeight: 30
    radius: height / 2

    color: root.active
        ? Qt.rgba(root.activeColor.r, root.activeColor.g, root.activeColor.b, 0.18)
        : mouse.containsMouse
            ? Root.Theme.surfaceHover
            : Root.Theme.surface

    border.width: root.active ? 1 : 0
    border.color: root.activeColor

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: root.active ? root.activeColor : Root.Theme.textMuted
        font.family: Root.Theme.fontFamily
        font.pixelSize: 14
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
