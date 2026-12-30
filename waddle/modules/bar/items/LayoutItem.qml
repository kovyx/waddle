import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    shownInBar: Hypr.layouts.length > 1 || (Config.o.bar.layoutAlways && Hypr.layoutCode !== "")
    tip: Hypr.layoutName
    onClicked: Hypr.nextLayout()
    onScrolled: Hypr.nextLayout()
    Roll { text: Hypr.layoutCode; size: 18; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 1 }
}
