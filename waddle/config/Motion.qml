pragma Singleton
import QtQuick
import Quickshell

// One place for every duration and curve, so "animation speed" and "off" really cover everything.
Singleton {
    id: root
    readonly property var m: Config.o.motion
    readonly property bool on: m.level !== "off"
    readonly property bool moves: m.level === "full"        // reduced keeps fades, drops movement
    readonly property real k: on ? (moves ? 1 : 0.6) / Math.max(0.25, m.speed) : 0

    readonly property real k2: Math.max(0.4, m.speed)      // for springs, where more is faster
    readonly property int fast: 130 * k
    readonly property int normal: 240 * k
    readonly property int slow: 420 * k
    readonly property int enter: (m.style === "snappy" ? 240 : m.style === "gentle" ? 520 : 400) * k
    readonly property int exit: (m.style === "gentle" ? 260 : 170) * k

    readonly property int type: !moves ? Easing.OutQuad
        : m.style === "bouncy" ? Easing.OutBack
        : m.style === "snappy" ? Easing.OutExpo
        : m.style === "gentle" ? Easing.InOutSine : Easing.OutCubic
    readonly property real overshoot: 1.5
    readonly property int step: moves && m.stagger ? 28 * k : 0
}
