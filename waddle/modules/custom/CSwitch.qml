import qs.widgets
CRow { id: r; head: width - th.px(80); Toggle { checked: !!r.value; onToggled: v => r.put(v) } }
