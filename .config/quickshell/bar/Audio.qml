import Quickshell.Services.Pipewire
import QtQuick
import ".." as Root

BarItem {
    id: root

    required property var windowController

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property int volumePercent: sink && sink.audio ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

    PwObjectTracker {
        objects: [ root.sink ]
    }

    function volumeIcon() {
        if (root.muted) return "󰝟"
        if (root.volumePercent < 34) return ""
        if (root.volumePercent < 67) return ""
        return ""
    }

    icon: root.volumeIcon()
    iconColor: Root.Theme.audio
    label: root.muted ? "Muted" : root.volumePercent + "%"
    onClicked: root.windowController.toggle("audio")
}
