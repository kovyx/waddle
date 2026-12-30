import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
DW { id: w; glass: false; Bands { mode: ["bars", "mirror", "wave", "ring"][w.style] ?? "bars"; width: th.px(w.style === 3 ? 260 : 420); height: th.px(w.style === 3 ? 260 : 130); count: w.style === 3 ? 72 : 48; tone: th.dark ? th.accent : "#ffffff"
    Rectangle { visible: !Viz.active; anchors { bottom: parent.bottom } width: parent.width; height: 2; radius: 1; color: "#55ffffff" } } }
