import QtQuick
import qs.config
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var m: Config.o.motion
    Group {
        title: "Animations"
        OptPick { title: "Amount"; desc: "Reduced keeps soft fades and drops all movement"; path: "motion.level"; words: "animation off reduced disable"; options: [{ v: "full", t: "Full" }, { v: "reduced", t: "Reduced" }, { v: "off", t: "Off" }] }
        OptPick { title: "Feel"; path: "motion.style"; words: "bounce easing"; on: pg.m.level === "full"; options: [{ v: "bouncy", t: "Bouncy" }, { v: "smooth", t: "Smooth" }, { v: "snappy", t: "Snappy" }, { v: "gentle", t: "Gentle" }] }
        OptPick { title: "How panels open"; path: "motion.entrance"; words: "entrance"; on: pg.m.level === "full"; options: [{ v: "pop", t: "Pop" }, { v: "slide", t: "Slide" }, { v: "unfold", t: "Unfold" }, { v: "fade", t: "Fade" }] }
        OptSlide { title: "Speed"; path: "motion.speed"; from: 0.4; to: 2.5; step: 0.1; shows: 100; unit: "%"; on: pg.m.level !== "off" }
        OptToggle { title: "Stagger"; desc: "Tiles drop in one after another"; path: "motion.stagger"; on: pg.m.level === "full" }
    }
    Rectangle {
        visible: !Find.text
        width: parent.width; height: th.px(120); radius: th.corner("card", th.radiusM, 0); color: th.card
        Rectangle { id: ball; width: th.px(46); height: width; radius: th.corner("button", th.radiusS, width); color: th.accent; y: (parent.height - height) / 2; property bool far: false; x: far ? parent.width - width - th.px(30) : th.px(30); rotation: far && Motion.moves ? 180 : 0; Behavior on x { enabled: Motion.moves; Anim { duration: Motion.enter } } Behavior on rotation { enabled: Motion.moves; Anim { duration: Motion.enter } } }
        Txt { anchors.centerIn: parent; text: "Click to try it"; color: th.faint }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ball.far = !ball.far }
    }
}
