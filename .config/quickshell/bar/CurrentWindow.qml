import Quickshell.Hyprland
import QtQuick
import ".." as Root

BarItem {
    id: root

    readonly property var toplevel: Hyprland.activeToplevel

    function prettyName(appId, title) {
        if (!appId || appId.length === 0)
            return title && title.length > 0 ? title : "Desktop"

        const id = appId.toLowerCase()

        if (id.includes("code") || id.includes("vscodium")) return "VS Code"
        if (id.includes("firefox")) return "Firefox"
        if (id.includes("chromium")) return "Chromium"
        if (id.includes("chrome")) return "Chrome"
        if (id.includes("alacritty")) return "Alacritty"
        if (id.includes("kitty")) return "Kitty"
        if (id.includes("thunar")) return "Thunar"
        if (id.includes("discord")) return "Discord"
        if (id.includes("spotify")) return "Spotify"
        if (id.includes("steam")) return "Steam"

        const clean = appId.replace(/^org\./, "").split(".").pop()
        return clean.length > 0
            ? clean.charAt(0).toUpperCase() + clean.slice(1)
            : "Desktop"
    }

    icon: "󰖯"
    iconColor: Root.Theme.redHover
    label: root.toplevel
        ? root.prettyName(root.toplevel.appId, root.toplevel.title)
        : "Desktop"
    maxLabelWidth: 130
    clickable: false
}
