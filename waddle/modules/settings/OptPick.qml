import qs.widgets
Opt { id: o; property var options: []; Segments { options: o.options; value: o.value; onPicked: v => o.put(v) } }
