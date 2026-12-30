import QtQuick
import qs.config
import "../config/colors.js" as C
Rectangle {
    id: f
    readonly property string kind: "field"
    readonly property var look: th.kind("field")
    readonly property color ink: look.off ? C.ink(Qt.color(look.off)) : th.text
    property alias text: input.text
    property alias input: input
    property string placeholder: ""
    property color hintColor: look.off ? Qt.alpha(ink, 0.55) : th.faint
    property color iconColor: look.off ? ink : th.sub
    property string icon: ""
    property bool secret: false
    property real fontSize: 13
    property bool mono: false
    signal accepted(string text)
    signal edited(string text)
    implicitWidth: th.px(220); implicitHeight: th.px(36)
    radius: th.corner("field", th.radiusM, height)
    color: look.off ?? th.card
    border.width: input.activeFocus ? 2 : look.edge !== undefined ? th.px(look.edge) : 1
    border.color: input.activeFocus ? look.on ?? th.accent : look.line ?? (look.edge ? th.accent : th.outline)
    Behavior on border.color { CFade {} }
    Icon { id: ic; visible: f.icon !== ""; icon: f.icon; size: 18; color: f.iconColor; x: th.px(10); anchors.verticalCenter: parent.verticalCenter }
    TextInput {
        id: input
        anchors { fill: parent; leftMargin: ic.visible ? ic.x + ic.width + th.px(8) : th.px(14); rightMargin: th.px(12) }
        verticalAlignment: TextInput.AlignVCenter
        color: f.ink; selectionColor: th.accent; selectedTextColor: th.accentInk
        font.family: f.mono ? th.fontMono : th.fontUi
        font.pixelSize: Math.round(f.fontSize * th.scale)
        clip: true; selectByMouse: true
        echoMode: f.secret ? TextInput.Password : TextInput.Normal
        inputMethodHints: f.secret ? Qt.ImhSensitiveData | Qt.ImhNoPredictiveText : Qt.ImhNone
        onAccepted: f.accepted(text)
        onTextEdited: f.edited(text)
        Txt { anchors.fill: parent; visible: !input.text && !input.preeditText; text: f.placeholder; size: f.fontSize; color: f.hintColor }
    }
    TapHandler { onTapped: input.forceActiveFocus() }
}
