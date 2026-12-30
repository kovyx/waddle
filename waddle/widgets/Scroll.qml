import QtQuick
import qs.config
// Flickable column with a slim scrollbar and a soft wheel
Flickable {
    id: fl
    default property alias inner: col.data
    property alias spacing: col.spacing
    property real pad: 0
    contentWidth: width
    contentHeight: col.implicitHeight + pad * 2
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    Column { id: col; x: fl.pad; y: fl.pad; width: fl.width - fl.pad * 2; spacing: th.px(8) }
    WheelScroll { flick: fl }
    ScrollMark { flick: fl }
}
