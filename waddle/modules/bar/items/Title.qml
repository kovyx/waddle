import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    readonly property var win: Hypr.active
    readonly property bool here: Hypr.monitor?.name === bar?.monitor?.name
    readonly property string app: win?.wayland?.appId ?? ""
    property string title: ""
    readonly property string wanted: here && win?.activated !== false ? (win?.title ?? "") : ""
    onWantedChanged: swap()
    Component.onCompleted: title = wanted
    function swap(): void { if (Motion.moves && title && wanted) flip.restart(); else title = wanted; }
    shownInBar: title !== ""; tip: title; sidePad: 8
    onClicked: Panels.toggle("overview", -1, bar.screen)
    onMiddleClicked: if (win) Hypr.closeWindow(win)
    AppIcon { size: 18; icon: Apps.iconFor(it.app); name: it.app; anchors.verticalCenter: parent.verticalCenter }
    Txt {
        id: lbl
        text: it.title; size: 12.5; font.weight: Font.Medium
        width: Math.min(implicitWidth, th.px(Config.o.bar.titleWidth)); height: parent.height
        transform: Translate { id: tr }
        SequentialAnimation {
            id: flip
            ParallelAnimation { Fade { target: lbl; property: "opacity"; to: 0 } Fade { target: tr; property: "y"; to: -8 } }
            ScriptAction { script: { it.title = it.wanted; tr.y = 10; } }
            ParallelAnimation { Fade { target: lbl; property: "opacity"; to: 1 } Anim { target: tr; property: "y"; to: 0 } }
        }
    }
}
