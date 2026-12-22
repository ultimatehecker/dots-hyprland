import QtQuick
import QtQuick.Controls.Basic as Controls

import "../Common"

Controls.Slider {
    id: slider
    implicitHeight: 32
    implicitWidth: 150
    from: 0
    to: 1
    leftPadding: 0
    rightPadding: 0
    opacity: enabled ? 1 : 0.4

    background: Rectangle {
        x: slider.leftPadding
        y: (slider.height - height) / 2
        width: slider.availableWidth
        height: 10
        radius: 5
        color: Theme.surface

        Rectangle {
            width: parent.width * slider.visualPosition
            height: parent.height
            radius: 5
            color: Theme.accent
        }
    }

    handle: Rectangle {
        x: slider.leftPadding + (slider.availableWidth - width) * slider.visualPosition
        y: (slider.height - height) / 2
        width: 6
        height: slider.pressed || slider.visualFocus ? 26 : 22
        radius: 3
        color: Theme.accent
        border.color: Theme.panel
        border.width: 1
    }
}
