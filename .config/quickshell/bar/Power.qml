import Quickshell
import QtQuick
import ".." as Root

BarItem {
    id: root

    required property var windowController

    icon: ""
    iconColor: Root.Theme.redHover
    label: ""
	onClicked: {
		Quickshell.execDetached(["wlogout"])
	}
}
