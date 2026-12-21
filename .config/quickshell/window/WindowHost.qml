import Quickshell
import Quickshell.Hyprland
import QtQuick
import ".." as Root

PanelWindow {
    id: root

	property string currentPage: ""

	readonly property real barWidth: root.screen ? Math.min(root.screen.width * Root.Theme.barWidthRatio, Root.Theme.barMaxWidth) : Root.Theme.barMaxWidth
	readonly property real barSideMargin: root.screen ? (root.screen.width - root.barWidth) / 2 : 0

    function open(page) {
        currentPage = page
    }

    function close() {
        currentPage = ""
    }

    function toggle(page) {
        currentPage = currentPage === page ? "" : page
    }

    anchors {
        top: true
        right: true
    }

    margins {
        top: Root.Theme.barTopMargin + Root.Theme.barHeight + Root.Theme.popupTopGap
        right: Math.round(root.barSideMargin)
    }

    implicitWidth: Root.Theme.popupWidth
    implicitHeight: loader.item ? loader.item.implicitHeight : 1

    color: "transparent"
    visible: currentPage !== ""
    aboveWindows: true
    focusable: true
    exclusionMode: ExclusionMode.Ignore

    onVisibleChanged: {
        if (visible)
            Qt.callLater(() => focusGrab.active = true)
        else
            focusGrab.active = false
    }

    HyprlandFocusGrab {
        id: focusGrab
        windows: [ root ]
        onCleared: {
            if (root.visible)
                root.close()
        }
    }

    Loader {
        id: loader
        anchors.fill: parent

        sourceComponent: {
            switch (root.currentPage) {
            case "wifi": return wifiComponent
            case "bluetooth": return bluetoothComponent
            case "audio": return audioComponent
            case "battery": return batteryComponent
            case "power": return powerComponent
            default: return null
            }
        }
    }

    Component {
        id: wifiComponent
        WifiWindow { host: root }
    }

    Component {
        id: bluetoothComponent
        BluetoothWindow { host: root }
    }

    Component {
        id: audioComponent
        AudioWindow { host: root }
    }

    Component {
        id: batteryComponent
        BatteryWindow { host: root }
    }

    Component {
        id: powerComponent
        PowerWindow { host: root }
    }
}
