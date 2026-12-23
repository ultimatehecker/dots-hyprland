import QtQuick

Rectangle {
    id: group

    default property alias content: contentRow.data
    property int spacing: Theme.statusIconSpacing
    property int horizontalPadding: Theme.statusPadding

    implicitWidth: contentRow.implicitWidth + horizontalPadding * 2
    implicitHeight: Theme.statusHeight
    radius: height / 2
    color: hover.hovered ? Theme.statusHover : Theme.statusBackground
    anchors.verticalCenter: parent.verticalCenter

    Behavior on color {
        ColorAnimation {
            duration: 150
        }
    }

    HoverHandler {
        id: hover
    }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: group.spacing
    }
}
