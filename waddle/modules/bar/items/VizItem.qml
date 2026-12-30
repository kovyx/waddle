import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem { id: it; shownInBar: Media.playing; panel: "media"; tip: Media.title; Bands { width: th.px(92); height: it.height - th.px(12); anchors.verticalCenter: parent.verticalCenter; mode: "mirror"; count: 18 } }
