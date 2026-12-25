import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic as Controls

Rectangle {
	id: root
	color: "#101010"

	property date now: new Date()
	property bool failed: false
	property bool busy: false
	property bool options: false
	property bool reveal: false

	Timer {
		interval: 1000
		running: true
		repeat: true
		onTriggered: root.now = new Date()
	}

	Image {
		anchors.fill: parent
		source: "background.jpg"
		fillMode: Image.PreserveAspectCrop
	}

	readonly property string preferredMonitor: {
		const screens = Qt.application.screens
		
		for (const screen of screens) {
        	if (screen.name.startsWith("HDMI")) return screen.name
    	}

    	// Fall back to the laptop display
    	for (const screen of screens) {
        	if (screen.name.startsWith("DP-4")) return screen.name
    	}

		return screens.length ? screens[0].name : ""
	}

	MouseArea {
		anchors.fill: parent
		onClicked: {
			root.reveal = true
			password.forceActiveFocus()
		}
	}

	component LockLabel: Text {
		required property int offset

		anchors.centerIn: parent
		anchors.verticalCenterOffset: offset
		font.family: "Inter"
		color: "white"
		textFormat: Text.PlainText
	}

	Item {
		id: panel
		anchors.fill: parent
		visible: root.reveal || Screen.name === root.preferredMonitor

		LockLabel {
			offset: -210
			text: Qt.formatTime(root.now, "HH:mm")
			font.pointSize: 60
			font.bold: true
		}

		LockLabel {
			offset: -125
			text: Qt.formatDate(root.now, "dddd, d MMMM")
			color: "#d0d0d0"
			font.pointSize: 18
			font.weight: Font.Medium
		}

		LockLabel {
			offset: -15
			text: user.text
			font.pointSize: 17
			font.weight: Font.Medium
			visible: !root.options
		}

		Rectangle {
			anchors.centerIn: parent
			anchors.verticalCenterOffset: 45
			width: 340
			height: 52
			radius: 26
			color: "#99101010"
			border.width: 1
			border.color: root.failed ? "#ff3030" : root.busy ? "white" : keyboard.capsLock ? "#ffb454" : "#30ffffff"

			TextInput {
				id: password
				anchors.fill: parent
				anchors.leftMargin: 20
				anchors.rightMargin: 20
				horizontalAlignment: TextInput.AlignHCenter
				verticalAlignment: TextInput.AlignVCenter
				focus: true
				clip: true
				readOnly: root.busy || root.options
				echoMode: TextInput.Password
				passwordMaskDelay: 0
				passwordCharacter: "●"
				font.pixelSize: 15
				font.letterSpacing: 4
				color: "white"
				cursorDelegate: Item {
					width: 0
				}

				onTextEdited: root.failed = false
				onAccepted: {
					if (readOnly || !user.text.trim() || length === 0) return

					if (Application.arguments.indexOf("--test-mode") !== -1) {
						clear()

						root.failed = true

						forceActiveFocus()
						return
					}

					if (sessions.currentIndex < 0) return

					root.busy = true
					root.failed = false

					sddm.login(user.text.trim(), text, sessions.currentIndex)
					clear()
				}
			}

			LockLabel {
				offset: 0
				visible: password.length === 0
				text: root.failed ? "Incorrect password" : "Enter password"
				color: root.failed ? "#ff3030" : "white"
				font.italic: true
				font.pixelSize: 12
			}
		}

		LockLabel {
			offset: 105
			visible: !root.options
			text: sessions.currentIndex < 0 ? "No sessions found" : "Press Enter to unlock"
			color: "#80ffffff"
			font.pixelSize: 11
		}

		Controls.TextField {
            id: user
            visible: root.options
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -15
            width: 340
            text: "hecker"
            onAccepted: root.toggleOptions()
        }

        Controls.ComboBox {
            id: sessions
            visible: root.options
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 105
            width: 340
            model: sessionModel
            textRole: "name"
            valueRole: "file"

            Component.onCompleted: {
                currentIndex = count ? Math.max(0, sessionModel.lastIndex) : -1

                for (let i = 0; i < count; i++) {
                    const file = String(valueAt(i)).split("/").pop()

                    if (file === "hyprland.desktop") currentIndex = i
                }
            }
        }
	}

	function toggleOptions() {
		if (busy) return

		reveal = true
		options = !options

		password.clear()

		if (options) {
			user.forceActiveFocus()
		} else {
			password.forceActiveFocus()
		}
	}

	Shortcut {
		sequence: "F2"
		onActivated: root.toggleOptions()
	}

	Connections {
		target: sddm

		function onLoginFailed() {
			if (!root.busy) return

			root.busy = false
			root.failed = true

			password.forceActiveFocus()
		}
	}
}
