import QtQuick
import QtQuick.Layouts
import ".." as Root

Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    property bool showBackButton: false
    property bool showCloseButton: false

    // Controls immediately after the title, such as the active Wi-Fi chip.
    property alias headerLeadingActions: headerLeadingActions.data

    // Controls pinned to the right side of the header.
    property alias headerTrailingActions: headerTrailingActions.data

    // Kept for compatibility with older window files. It maps to the right side.
    property alias headerActions: headerTrailingActions.data

    default property alias content: contentArea.data

    signal backRequested()
    signal closeRequested()

    implicitWidth: Root.Theme.popupWidth
    implicitHeight: 430

    radius: Root.Theme.popupRadius
    color: Root.Theme.popupBackground

    border.width: 1
    border.color: Root.Theme.border

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                visible: root.showBackButton
                implicitWidth: 28
                implicitHeight: 28
                radius: height / 2
                color: backMouse.containsMouse ? Root.Theme.surfaceHover : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "󰅁"
                    color: Root.Theme.text
                    font.family: Root.Theme.fontFamily
                    font.pixelSize: 16
                }

                MouseArea {
                    id: backMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.backRequested()
                }
            }

            Text {
                text: root.title
                color: Root.Theme.text
                font.family: Root.Theme.fontFamily
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }

            RowLayout {
                id: headerLeadingActions
                spacing: 7
            }

            Item {
                Layout.fillWidth: true
            }

            RowLayout {
                id: headerTrailingActions
                spacing: 8
            }

            Rectangle {
                visible: root.showCloseButton
                implicitWidth: 28
                implicitHeight: 28
                radius: height / 2
                color: closeMouse.containsMouse ? Root.Theme.surfaceHover : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "󰅖"
                    color: Root.Theme.textMuted
                    font.family: Root.Theme.fontFamily
                    font.pixelSize: 15
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested()
                }
            }
        }

        Text {
            visible: root.subtitle !== ""
            text: root.subtitle
            color: Root.Theme.textMuted
            font.family: Root.Theme.fontFamily
            font.pixelSize: 11
            Layout.fillWidth: true
        }

        Rectangle {
            visible: root.subtitle !== ""
            Layout.fillWidth: true
            implicitHeight: 1
            color: Root.Theme.border
        }

        Item {
            id: contentArea
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
