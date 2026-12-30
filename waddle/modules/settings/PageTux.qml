import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    width: parent?.width ?? 0
    readonly property bool on: Config.o.pet.enabled
    Item { width: parent.width; height: th.px(130); Tux { id: t; size: 120; anchors.horizontalCenter: parent.horizontalCenter; TapHandler { onTapped: t.hop() } } }
    Group {
        title: "Tux, your roommate"
        OptToggle { title: "Tux lives on the desktop"; desc: "Click him for a chat, stroke him, pick him up and throw him"; path: "pet.enabled"; words: "penguin pet companion" }
        OptPick { title: "Where"; path: "pet.where"; on: Config.o.pet.enabled; words: "windows walk"; options: [{ v: "desktop", t: "Behind windows" }, { v: "over", t: "On top of windows" }] }
        OptSlide { title: "Size"; path: "pet.size"; from: 32; to: 200; step: 2; unit: " px" }
        OptSlide { title: "Energy"; path: "pet.energy"; from: 0.2; to: 3; step: 0.1; shows: 100; unit: "%" }
        OptToggle { title: "Let him talk"; path: "pet.talk"; words: "speech bubble" }
        OptToggle { title: "Dances to music"; path: "pet.dance" }
    }
}
