import QtQuick
import ".." as Root

Rectangle {
    id: root

    property bool checked: false

    property color activeColor: Root.Theme.red
    property color inactiveColor: Root.Theme.surfaceHover

    signal toggled(bool checked)

    implicitWidth: 48
    implicitHeight: 26

    radius: height / 2

    color: root.checked
        ? root.activeColor
        : root.inactiveColor

    opacity: root.enabled ? 1.0 : 0.45

    Behavior on color {
        ColorAnimation {
            duration: 120
        }
    }

    Rectangle {
        width: 20
        height: 20

        radius: height / 2

        anchors.verticalCenter: parent.verticalCenter

        x: root.checked
            ? parent.width - width - 3
            : 3

        color: Root.Theme.text

        Behavior on x {
            NumberAnimation {
                duration: 140
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent

        enabled: root.enabled

        cursorShape: Qt.PointingHandCursor

        onClicked:
            root.toggled(!root.checked)
    }
}