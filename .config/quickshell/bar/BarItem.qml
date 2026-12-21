import QtQuick
import QtQuick.Layouts
import ".." as Root

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property color iconColor: Root.Theme.text
    property color labelColor: Root.Theme.text
    property int iconSize: 15
    property int labelSize: 13
    property int maxLabelWidth: 180
    property bool clickable: true

    signal clicked()

    implicitWidth: row.implicitWidth + 14
    implicitHeight: 30
    radius: 7
    color: mouse.containsMouse && clickable ? Root.Theme.surfaceHover : "transparent"

    Behavior on color {
        ColorAnimation { duration: 100 }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            visible: root.icon !== ""
            text: root.icon
            color: root.iconColor
            font.family: Root.Theme.fontFamily
            font.pixelSize: root.iconSize
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            visible: root.label !== ""
            text: root.label
            color: root.labelColor
            font.family: Root.Theme.fontFamily
            font.pixelSize: root.labelSize
            elide: Text.ElideRight
            Layout.maximumWidth: root.maxLabelWidth
            verticalAlignment: Text.AlignVCenter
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
