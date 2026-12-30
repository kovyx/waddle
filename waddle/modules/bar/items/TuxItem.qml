import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    panel: "launcher"; tip: "Apps"; sidePad: 7
    onRightClicked: Panels.settings("look")
    onHoveredChanged: if (hovered) tux.waddle()
    onLitChanged: if (lit) tux.hop()
    Tux { id: tux; visible: Theme.a.penguin; tint: it.lit ? th.accentInk : th.accent; size: Math.max(16, Config.o.bar.height * 0.64); anchors.verticalCenter: parent.verticalCenter }
    Icon { visible: !Theme.a.penguin; icon: "apps"; size: 21; anchors.verticalCenter: parent.verticalCenter; color: it.lit ? th.accentInk : th.text }
    Connections { target: Notifs; function onArrived() { tux.hop(); } }
}
