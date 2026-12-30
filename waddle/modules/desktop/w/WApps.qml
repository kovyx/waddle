import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
DW {
    id: w
    pad: 12
    Grid {
        columns: w.style === 1 ? 1 : w.style === 2 ? 3 : 12; spacing: th.px(8)
        Repeater { model: Config.list(Config.o.dock.pinned); Tap { id: a; required property string modelData; readonly property var e: Apps.find(modelData); flat: true; width: th.px(58); height: width; radius: th.corner("tile", th.radiusM, height); enabledTap: !w.preview; onClicked: if (e) Apps.launch(e); AppIcon { anchors.centerIn: parent; size: 40; icon: a.e?.icon ?? a.modelData; name: a.e?.name ?? a.modelData; scale: a.hovered && Motion.moves ? 1.15 : 1; Behavior on scale { Anim {} } } } }
    }
}
