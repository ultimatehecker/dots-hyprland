import Quickshell.Services.Mpris
import QtQuick
import ".." as Root

BarItem {
    id: root

    readonly property var player: Mpris.players.values.find(p => p.isPlaying)
        ?? Mpris.players.values[0]
        ?? null

    icon: root.player && root.player.isPlaying ? "󰎆" : "󰎇"
    iconColor: Root.Theme.media
    maxLabelWidth: 260

    label: {
        if (!root.player)
            return "Nothing playing"

        const artist = root.player.trackArtist || "Unknown Artist"
        const title = root.player.trackTitle || "Unknown Track"
        return `${artist} — ${title}`
    }

    onClicked: {
        if (root.player && root.player.canTogglePlaying)
            root.player.togglePlaying()
    }
}
