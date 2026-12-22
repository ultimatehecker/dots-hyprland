import QtQuick
import QtQuick.Controls.Basic as Controls
import "../Common"

Controls.AbstractButton {
	id: control

	property string symbol: ""
	property string hint: ""
	property color ink: Theme.text
	property color idle: "transparent"
	property int iconSize: 17
	property bool filled: false

	hoverEnabled: true
	implicitWidth: text ? caption.implicitWidth + 24 : 30
	implicitHeight: 30
	opacity: enabled ? 1 : 0.45

	Accessible.name: hint || text || symbol
	Controls.ToolTip.visible: hovered && hint.length > 0
	Controls.ToolTip.delay: 500
	Controls.ToolTip.text: hint

	background: Rectangle {
		radius: height / 2
		color: control.filled ? Theme.accent : control.hovered || control.visualFocus ? Theme.hover : control.idle
		opacity: control.down ? 0.7 : 1

		Behavior on color {
			ColorAnimation {
				duration: 100
			}
		}
	}

	contentItem: Item {
		Icon {
			visible: control.symbol !== ""
			anchors.centerIn: parent
			name: control.symbol
			size: control.iconSize
			ink: control.filled ? Theme.onAccent : control.ink
		}

		Label {
			id: caption
			anchors.centerIn: parent
			text: control.text
			color: control.filled ? Theme.onAccent : control.ink
			font.weight: Font.Medium
		}
	}
}
