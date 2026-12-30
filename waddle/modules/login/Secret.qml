import QtQuick
import qs.config
import qs.widgets
// Password box. Every character drops in as a little shape.
Rectangle {
    id: s
    property alias input: input
    property alias text: input.text
    property bool bad: false
    property bool busy: false
    property bool reveal: false
    property bool plain: false        // for questions that are not secret
    property bool caps: false
    property string hint: "Password"
    property string go: "Log in"
    signal accepted(string text)
    signal edited()
    readonly property bool hidden: !reveal && !plain
    height: th.px(54); radius: th.corner("lockField", 999, height)
    color: Qt.alpha(th.text, input.activeFocus ? 0.12 : 0.08)
    border.width: 2; border.color: bad ? th.bad : input.activeFocus ? th.accent : "transparent"
    Behavior on border.color { CFade {} }
    ListModel { id: marks }
    function sync(): void {
        while (marks.count > input.text.length) marks.remove(marks.count - 1);
        while (marks.count < input.text.length) marks.append({ kind: Config.o.login.shapes ? Math.floor(Math.random() * 4) : 0, tone: Config.o.login.shapes ? Math.floor(Math.random() * 3) : 0 });
    }
    Icon { id: ic; x: th.px(18); anchors.verticalCenter: parent.verticalCenter; icon: s.busy ? "hourglass_top" : s.plain ? "password" : "lock"; fill: true; size: 20; color: s.bad ? th.bad : th.sub }
    Item {
        id: box
        anchors { left: ic.right; leftMargin: th.px(12); right: tail.left; rightMargin: th.px(6); top: parent.top; bottom: parent.bottom }
        clip: true
        TextInput {
            id: input
            anchors.fill: parent; verticalAlignment: TextInput.AlignVCenter; readOnly: s.busy
            color: s.hidden ? "transparent" : th.text; selectionColor: s.hidden ? "transparent" : th.accent; selectedTextColor: s.hidden ? "transparent" : th.accentInk
            cursorDelegate: Rectangle { width: 2; color: th.accent; visible: !s.hidden && input.activeFocus }
            font.family: th.fontUi; font.pixelSize: th.px(17); echoMode: s.hidden ? TextInput.Password : TextInput.Normal
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
            onAccepted: if (text) s.accepted(text)
            onTextChanged: { s.sync(); s.edited(); }
            Keys.priority: Keys.BeforeItem
            // a capital without Shift, or a small letter with it: Caps Lock is on
            Keys.onPressed: e => { if (e.key === Qt.Key_CapsLock) s.caps = !s.caps; else if (/^[a-zA-Z]$/.test(e.text) && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier))) s.caps = (e.text === e.text.toUpperCase()) !== !!(e.modifiers & Qt.ShiftModifier); e.accepted = false; }
        }
        Txt { anchors.fill: parent; visible: !input.text; text: s.busy ? "Checking" : s.hint; size: 15; color: th.sub }
        Row {
            id: row
            visible: s.hidden; spacing: th.px(8); height: parent.height
            x: Math.min(0, box.width - width - th.px(4))
            Behavior on x { enabled: Motion.moves; Fade {} }
            Repeater {
                model: marks
                Item {
                    id: m
                    required property int kind
                    required property int tone
                    required property int index
                    width: th.px(13); height: row.height
                    Rectangle {
                        id: dot
                        anchors.centerIn: parent; width: m.kind === 3 ? th.px(6) : th.px(m.kind === 2 ? 11 : 13); height: th.px(m.kind === 2 ? 11 : 13)
                        radius: m.kind === 0 ? width / 2 : m.kind === 3 ? width / 2 : th.px(3); rotation: m.kind === 2 ? 45 : m.kind === 3 ? 24 : 0
                        color: s.bad ? th.bad : m.tone === 0 ? th.accent : m.tone === 1 ? th.accent2 : th.text
                        SequentialAnimation on scale { running: s.busy && Motion.moves; loops: Animation.Infinite; PauseAnimation { duration: Math.max(0, m.index) * 60 } NumberAnimation { to: 0.5; duration: 220; easing.type: Easing.InOutSine } NumberAnimation { to: 1; duration: 220; easing.type: Easing.InOutSine } PauseAnimation { duration: 300 } }
                        Component.onCompleted: if (Motion.moves) drop.start()
                        ParallelAnimation { id: drop; NumberAnimation { target: dot; property: "scale"; from: 0; to: 1; duration: 260; easing.type: Easing.OutBack; easing.overshoot: 2.4 } NumberAnimation { target: dot; property: "anchors.verticalCenterOffset"; from: -th.px(16); to: 0; duration: 260; easing.type: Easing.OutBack } }
                    }
                }
            }
        }
    }
    Row {
        id: tail
        anchors { right: parent.right; rightMargin: th.px(7); verticalCenter: parent.verticalCenter }
        spacing: th.px(2)
        Icon { visible: s.caps; icon: "keyboard_capslock"; size: 20; color: th.warn; anchors.verticalCenter: parent.verticalCenter }
        IconBtn { visible: input.text !== "" && !s.plain; size: 36; iconSize: 19; flat: true; radius: height / 2; icon: s.reveal ? "visibility_off" : "visibility"; label: "Show password"; onClicked: { s.reveal = !s.reveal; input.forceActiveFocus(); } }
        IconBtn { size: 40; radius: th.corner("button", 999, height); icon: "arrow_forward"; label: s.go; active: input.text !== "" && !s.busy; onClicked: if (input.text) s.accepted(input.text) }
    }
}
