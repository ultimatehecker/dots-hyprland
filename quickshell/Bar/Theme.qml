pragma Singleton

import QtQuick
import Quickshell

Singleton {
    // Navigation bar
    readonly property color background: "#121212"
    readonly property color barBorder: "#1c1c1c"

    readonly property int barHeight: 34
    readonly property int barBorderWidth: 1

    // Foregrounds
    readonly property color text: "#e5e1e8"
    readonly property color muted: "#c2bec6"
    readonly property color secondaryText: "#b9b5be"
    readonly property color accent: "#ff1f1f"

    // Additional colors
    readonly property color warm: "#efb776"
    readonly property color low: "#ff988c"
    readonly property color separator: "#66636a"

    // Typography
    readonly property string font: "Inter"
    readonly property string symbols: "Material Symbols Rounded"

    readonly property int textSize: 12
    readonly property int iconSize: 17

    // Launcher
    readonly property int launcherSize: 26
    readonly property int launcherIconSize: 18
    readonly property int launcherMargin: 8

    // Status groups
    readonly property color statusBackground: "#212121"
    readonly property color statusHover: "#373737"
    readonly property color statusBorder: "#2b2b2b"

    readonly property int statusHeight: barHeight - 8
    readonly property int statusPadding: 10
    readonly property int statusSpacing: 4
    readonly property int statusIconSpacing: 10

    // Workspaces
    readonly property color pill: "#292929"
    readonly property color hover: "#5c5c5c"
    readonly property color workspaceBorder: "#252427"

    readonly property string workspaceStyle: "numbers"

    readonly property int workspaceWidth: 36
    readonly property int workspaceActiveWidth: 42
    readonly property int workspaceHeight: 20
    readonly property int workspaceSpacing: 5
}
