import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import ".." as Root

WindowFrame {
    id: root

    required property var host

    readonly property var battery: UPower.displayDevice
    readonly property int percentage: {
        if (!root.battery || !root.battery.ready) return 0
        const p = root.battery.percentage
        return Math.max(0, Math.min(100, Math.round(p <= 1 ? p * 100 : p)))
    }

    title: "Battery"
    subtitle: UPower.onBattery ? "Running on battery" : "Connected to power"
    implicitHeight: 260

    onCloseRequested: root.host.close()

    function duration(seconds) {
        if (!seconds || seconds <= 0) return "—"
        const hours = Math.floor(seconds / 3600)
        const minutes = Math.floor((seconds % 3600) / 60)
        return `${hours}h ${minutes}m`
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        Text {
            text: root.percentage + "%"
            color: Root.Theme.text
            font.family: Root.Theme.fontFamily
            font.pixelSize: 32
            font.bold: true
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 8
            radius: 4
            color: Root.Theme.surface

            Rectangle {
                width: parent.width * root.percentage / 100
                height: parent.height
                radius: parent.radius
                color: root.percentage <= 15 ? Root.Theme.redHover : Root.Theme.battery
            }
        }

        Text {
            text: UPower.onBattery
                ? "Time remaining: " + root.duration(root.battery ? root.battery.timeToEmpty : 0)
                : "Time to full: " + root.duration(root.battery ? root.battery.timeToFull : 0)
            color: Root.Theme.textMuted
            font.family: Root.Theme.fontFamily
            font.pixelSize: 12
        }

        Text {
            text: root.battery ? "Power rate: " + Math.abs(root.battery.changeRate).toFixed(1) + " W" : ""
            color: Root.Theme.textMuted
            font.family: Root.Theme.fontFamily
            font.pixelSize: 12
        }
    }
}
