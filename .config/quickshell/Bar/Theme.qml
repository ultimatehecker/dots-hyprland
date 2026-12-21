pragma Singleton

import QtQuick
import Quickshell

Singleton {
    // Backgrounds
    readonly property color background: "#191919"
    readonly property color pill: "#343332"
    readonly property color hover: "#4a4846"

    // Foregrounds
    readonly property color text: "#e8e5e2"
    readonly property color muted: "#b2afac"
    readonly property color accent: "#e2dedb"

    // Status colors
    readonly property color warm: "#efb776"
    readonly property color low: "#ff988c"

    // Typography
    readonly property string font: "Inter"
    readonly property string symbols: "Material Symbols Rounded"

    // Dimensions
    readonly property int barHeight: 32
    readonly property int textSize: 12
    readonly property int iconSize: 17

    // Preferences
    readonly property bool letters: false
}
