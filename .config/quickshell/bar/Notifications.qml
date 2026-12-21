import Quickshell.Io
import QtQuick
import ".." as Root

BarItem {
    id: root

    icon: "󰂚"
    iconColor: Root.Theme.notification
    label: ""

    Process {
        id: toggleNotifications
        command: ["swaync-client", "-t", "-sw"]
    }

    onClicked: toggleNotifications.running = true
}
