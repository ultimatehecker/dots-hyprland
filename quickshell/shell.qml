import QtQuick
import QtQuick.Controls.Basic as Controls
import Quickshell

import "Bar"

ShellRoot {
	Variants {
		model: Quickshell.screens

		PanelWindow {
			required property var modelData
			screen: modelData

        	id: bar
        	anchors {
            	top: true
            	left: true
            	right: true
        	}

        	implicitHeight: Theme.barHeight
        	exclusiveZone: Theme.barHeight
        	color: Theme.background

        	Rectangle {
            	anchors.fill: parent
            	color: Theme.background
            	border.width: Theme.barBorderWidth
            	border.color: Theme.barBorder
        	}

        	Controls.Button {
            	id: launcher
            	width: Theme.launcherSize
            	height: Theme.launcherSize
            	anchors.left: parent.left
            	anchors.leftMargin: Theme.launcherMargin
            	anchors.verticalCenter: parent.verticalCenter
            	hoverEnabled: true
            	padding: 0
            	display: Controls.AbstractButton.IconOnly
            	icon.source: "file:///usr/share/pixmaps/archlinux-logo.svg"
            	icon.width: Theme.launcherIconSize
            	icon.height: Theme.launcherIconSize
            	icon.color: Theme.text
            	background: Rectangle {
                	radius: height / 2
                	color: launcher.hovered ? Theme.statusHover : Theme.statusBackground
                	border.width: 1
                	border.color: Theme.statusBorder

                	Behavior on color {
                    	ColorAnimation {
                        	duration: 150
                    	}
                	}
            	}

            	HoverHandler {
                	cursorShape: Qt.PointingHandCursor
            	}

				onClicked: Quickshell.execDetached([
					"rofi",
    				"-show",
    				"drun",
    				"-config",
    				Quickshell.env("HOME") + "/.config/rofi/launcher/config.rasi"
				])
        	}

     		Workspaces {
            	id: spaces
            	anchors.centerIn: parent

            	readonly property real available: bar.width - 2 * (status.width + 20)

            	width: cell * Math.max(0, Math.min(count, Math.floor(available / cell)))
        	}

        	Status {
            	id: status
            	anchors.right: parent.right
            	anchors.rightMargin: 6
            	anchors.verticalCenter: parent.verticalCenter
            	panel: bar
        	}
    	}
	}	
}
