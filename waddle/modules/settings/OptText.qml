import QtQuick
import qs.config
import qs.widgets
Opt {
    id: o
    property real wide: 230
    property string placeholder: ""
    property var ok: null               // optional check
    Field { id: f; width: th.px(o.wide); text: o.value ?? ""; placeholder: o.placeholder; border.color: o.ok && !o.ok(text) ? th.bad : input.activeFocus ? th.accent : th.outline
        onEdited: t => wait.restart(); onAccepted: wait.triggered()
        Timer { id: wait; interval: 500; onTriggered: if (!o.ok || o.ok(f.text)) o.put(f.text) }
        Connections { target: o; function onValueChanged() { if (!f.input.activeFocus) f.text = o.value ?? ""; } } }
}
