import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
// Screensavers. Any key or a real mouse move ends it.
Scope {
    id: sv
    LazyLoader {
        active: Modes.saver && !Lock.locked
        Scope {
            Variants {
                model: Quickshell.screens
                PanelWindow {
                    id: win
                    required property var modelData
                    screen: modelData; color: "#000000"
                    WlrLayershell.namespace: "waddle-saver"; WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
                    exclusionMode: ExclusionMode.Ignore; anchors { left: true; right: true; top: true; bottom: true }
                    readonly property string kind: Config.o.effects.saver
                    property real seen: 0; NumberAnimation on seen { from: 0; to: 1; duration: 1400 }
                    Fx { anchors.fill: parent; opacity: win.seen; kind: ({ warp: "live-warp", matrix: "live-matrix", clock: "live-nebula", tux: "live-aurora" })[win.kind] ?? "live-warp" }
                    // the DVD logo, but it is Tux
                    Tux {
                        id: b; visible: win.kind === "tux"; size: 130; property real vx: 170; property real vy: 130; property int hits: 0; x: 80; y: 60; opacity: win.seen
                        FrameAnimation { running: b.visible && Motion.on; onTriggered: { const dt = Math.min(0.05, frameTime); let hx = false, hy = false; b.x += b.vx * dt; b.y += b.vy * dt; if (b.x < 0 || b.x > win.width - b.width) { b.vx *= -1; b.x = Math.max(0, Math.min(win.width - b.width, b.x)); hx = true; } if (b.y < 0 || b.y > win.height - b.height) { b.vy *= -1; b.y = Math.max(0, Math.min(win.height - b.height, b.y)); hy = true; } if (hx || hy) { b.hits++; b.waddle(); } if (hx && hy) corner.opacity = 1; } }
                    }
                    Txt { id: corner; anchors.centerIn: parent; opacity: 0; text: "THE CORNER!!!"; display: true; size: 90; color: "#ffffff"; onOpacityChanged: if (opacity === 1) bye.restart(); Behavior on opacity { Fade { duration: 300 } } Timer { id: bye; interval: 3000; onTriggered: corner.opacity = 0 } }
                    Column { visible: win.kind === "clock"; anchors.centerIn: parent; opacity: win.seen; SequentialAnimation on anchors.verticalCenterOffset { loops: Animation.Infinite; NumberAnimation { to: 60; duration: 40000; easing.type: Easing.InOutSine } NumberAnimation { to: -60; duration: 40000; easing.type: Easing.InOutSine } } Roll { anchors.horizontalCenter: parent.horizontalCenter; text: Clock.time; size: 240; color: "#ffffff" } Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(Clock.now, "dddd d MMMM"); size: 22; color: "#ccffffff" } }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.BlankCursor; property point p: Qt.point(-1, -1); onPositionChanged: m => { if (p.x < 0) p = Qt.point(m.x, m.y); else if (Math.hypot(m.x - p.x, m.y - p.y) > 24) Modes.saver = false; } onClicked: Modes.saver = false; onWheel: Modes.saver = false }
                    Item { focus: true; Keys.onPressed: Modes.saver = false }
                }
            }
        }
    }
    IdleMonitor { enabled: Hypr.present && Config.o.effects.saverMinutes > 0 && !Idle.caffeine; respectInhibitors: true; timeout: Math.max(30, Config.o.effects.saverMinutes * 60); onIsIdleChanged: { if (isIdle && !Lock.locked && !Panels.current) Modes.saver = true; else if (!isIdle) Modes.saver = false; Usage.away = isIdle; } }
}
