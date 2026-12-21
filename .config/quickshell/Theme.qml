pragma Singleton

import Quickshell
import QtQuick

Singleton {
    readonly property color barBackground: "#141414"
    readonly property color popupBackground: "#171717"

    readonly property color surface: "#1f1f1f"
    readonly property color surfaceHover: "#282828"
    readonly property color border: "#343434"

    readonly property color text: "#f2f2f2"
    readonly property color textMuted: "#999999"

    readonly property color red: "#ab0000"
    readonly property color redHover: "#c40000"

    // Functional icon colors.
    readonly property color media: "#d8b4a0"
    readonly property color wifi: "#f0a037"
    readonly property color bluetooth: "#5ba6e6"
    readonly property color audio: "#e88c67"
    readonly property color battery: "#82b987"
    readonly property color notification: "#dedede"

    readonly property string fontFamily: "JetBrainsMono Nerd Font"

    readonly property int barTopMargin: 5
    readonly property int barHeight: 43
    readonly property real barWidthRatio: 0.88
    readonly property int barMaxWidth: 1700

    // Exactly half the bar height, as you wanted.
    readonly property real barRadius: barHeight / 2

    readonly property int popupTopGap: 8
    readonly property int popupWidth: 420
    readonly property int popupRadius: 16
}
