import Quickshell
import QtQuick
import ".." as Root

BarItem {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    icon: "󰥔"
    iconColor: Root.Theme.textMuted
    label: Qt.formatDateTime(clock.date, "hh:mm AP")
    clickable: false
}
