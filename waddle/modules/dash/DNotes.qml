import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Item {
    id: n
    readonly property real lw: width * 0.46
    property string filter: "all"
    property string openNote: Notes.notes[0]?.id ?? ""
    Column {
        width: n.lw; height: parent.height; spacing: th.px(8)
        Txt { text: "To-do"; display: true; size: 32; height: th.px(38) }
        Field { id: f; width: parent.width; icon: "add"; placeholder: "Call mum tomorrow 17:30 !"; onAccepted: t => { Notes.addTask(t); text = ""; } Component.onCompleted: input.forceActiveFocus() }
        Item { width: parent.width; height: th.px(32); Segments { height: parent.height; width: th.px(210); options: [{ v: "all", t: "All" }, { v: "open", t: "Open" }, { v: "done", t: "Done" }]; value: n.filter; onPicked: v => n.filter = v } Btn { anchors.right: parent.right; height: parent.height; text: "Clear done"; visible: Notes.tasks.some(t => t.done); onClicked: Notes.clearDone() } }
        Scroll {
            width: parent.width; height: parent.height - y; spacing: th.px(4)
            Repeater {
                model: Notes.tasks.filter(t => n.filter === "all" || (n.filter === "done") === t.done).sort((a, b) => a.done - b.done || b.star - a.star)
                Rectangle {
                    id: r
                    required property var modelData
                    width: n.lw; height: th.px(modelData.at ? 50 : 42); radius: th.corner("row", th.radiusS, height); color: hh.hovered ? th.cardHover : th.card; Behavior on color { CFade {} }
                    HoverHandler { id: hh }
                    IconBtn { flat: true; size: 34; x: th.px(4); anchors.verticalCenter: parent.verticalCenter; icon: r.modelData.done ? "check_circle" : "radio_button_unchecked"; fill: r.modelData.done; iconColor: r.modelData.done ? th.accent : th.sub; onClicked: Notes.toggle(r.modelData.id) }
                    Column { x: th.px(42); width: parent.width - x - th.px(72); anchors.verticalCenter: parent.verticalCenter; Txt { width: parent.width; text: r.modelData.text; size: 13.5; font.strikeout: r.modelData.done; opacity: r.modelData.done ? 0.5 : 1 } Txt { visible: r.modelData.at > 0; text: Qt.formatDateTime(new Date(r.modelData.at), "ddd d MMM, HH:mm"); size: 11; color: !r.modelData.done && r.modelData.at < Date.now() ? th.bad : th.sub } }
                    Row { anchors { right: parent.right; rightMargin: th.px(4); verticalCenter: parent.verticalCenter } IconBtn { flat: true; size: 32; iconSize: 18; icon: "star"; fill: r.modelData.star; iconColor: r.modelData.star ? th.warn : th.faint; onClicked: Notes.star(r.modelData.id) } IconBtn { flat: true; size: 32; iconSize: 18; icon: "close"; opacity: hh.hovered ? 1 : 0; onClicked: Notes.dropTask(r.modelData.id) } }
                }
            }
        }
    }
    Column {
        x: n.lw + th.px(18); width: parent.width - x; height: parent.height; spacing: th.px(8)
        Item { width: parent.width; height: th.px(38); Txt { text: "Notes"; display: true; size: 32; height: parent.height } Btn { anchors.right: parent.right; height: th.px(34); icon: "add"; text: "New note"; onClicked: n.openNote = Notes.addNote() } }
        Scroll {
            width: parent.width; height: parent.height - y; spacing: 0
            Flow {
                width: parent.width; spacing: th.px(12); topPadding: th.px(8)
                Repeater {
                    model: Notes.notes.map(x => x.id)
                    Rectangle {
                        id: s
                        required property string modelData
                        required property int index
                        readonly property var note: Notes.notes.find(x => x.id === modelData) ?? ({ text: "", tone: 0 })
                        width: (parent.width - th.px(12)) / 2; height: Math.max(th.px(150), ed.contentHeight + th.px(54)); radius: th.px(5); color: [th.pal.accent, th.pal.accent2, "#f3d27a", "#e9e4da"][note.tone ?? 0]; rotation: ed.activeFocus ? 0 : [-1.2, 0.9, 0.6, -0.8][index % 4]; Behavior on rotation { Anim {} }
                        TextEdit { id: ed; x: th.px(14); y: th.px(14); width: parent.width - x * 2; height: Math.max(contentHeight, parent.height - th.px(50)); wrapMode: TextEdit.Wrap; color: "#1b1720"; font.family: th.fontUi; font.pixelSize: th.px(14); font.weight: Font.Medium; selectByMouse: true; selectionColor: "#551b1720"; Component.onCompleted: { text = s.note.text; if (!text && s.index === 0) forceActiveFocus(); } onTextChanged: if (text !== s.note.text) keep.restart(); Keys.onEscapePressed: Panels.close() }
                        Timer { id: keep; interval: 500; onTriggered: Notes.setNote(s.modelData, ed.text) }
                        Component.onDestruction: if (keep.running) Notes.setNote(s.modelData, ed.text)
                        Txt { visible: !ed.text && !ed.activeFocus; x: ed.x; y: ed.y; text: "Write here"; color: "#771b1720"; size: 14 }
                        IconBtn { anchors { right: parent.right; bottom: parent.bottom; margins: th.px(6) } flat: true; size: 28; iconSize: 17; icon: "delete"; iconColor: "#991b1720"; onClicked: Notes.dropNote(s.modelData) }
                    }
                }
            }
            Empty { visible: !Notes.notes.length; width: parent.width; title: "No notes"; body: "They can sit on the desktop too, as sticky notes" }
        }
    }
}
