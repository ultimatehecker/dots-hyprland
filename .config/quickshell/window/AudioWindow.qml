import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".." as Root

WindowFrame {
    id: root

    required property var host

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property int volumePercent: sink && sink.audio
        ? Math.round(sink.audio.volume * 100)
        : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

    title: "Audio"
    subtitle: root.sink ? (root.sink.description || root.sink.name) : "No output device"
    implicitHeight: 220

    onCloseRequested: root.host.close()

    PwObjectTracker {
        objects: [ root.sink ]
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 14

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: root.muted ? "󰝟" : ""
                color: Root.Theme.audio
                font.family: Root.Theme.fontFamily
                font.pixelSize: 18
            }

            Slider {
                Layout.fillWidth: true
                from: 0
                to: 1
                value: root.sink && root.sink.audio ? root.sink.audio.volume : 0
                onMoved: {
                    if (root.sink && root.sink.audio)
                        root.sink.audio.volume = value
                }
            }

            Text {
                text: root.volumePercent + "%"
                color: Root.Theme.text
                font.family: Root.Theme.fontFamily
                font.pixelSize: 12
            }
        }

        Button {
            text: root.muted ? "Unmute" : "Mute"
            enabled: root.sink && root.sink.audio
            onClicked: {
                if (root.sink && root.sink.audio)
                    root.sink.audio.muted = !root.sink.audio.muted
            }
        }
    }
}
