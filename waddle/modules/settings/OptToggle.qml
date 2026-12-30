import qs.widgets
Opt { id: o; Toggle { checked: !!o.value; onToggled: v => o.put(v) } }
