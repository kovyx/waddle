import QtQuick
import qs.config
import qs.widgets
// Base of a desktop widget. `glass` draws the frosted card, without it text sits right on the wallpaper.
Item {
    id: w
    property var cfg: ({})
    property string part: "widget/" + (cfg.t ?? "")
    property bool inside: false             // sits in a panel, which has its own glass
    readonly property QtObject th: Skins.of(part)
    readonly property bool dressed: Skins.slab(part) || (!inside && Skins.slab("widget"))
    property int style: cfg.s ?? 0
    property bool glass: true
    property bool preview: false
    readonly property bool boxed: (glass || dressed) && !inside
    property real pad: 18
    default property alias inner: body.data
    property alias body: body
    readonly property color ink: glass || dressed || inside ? th.text : "#ffffff"
    readonly property color dimInk: glass || dressed || inside ? th.sub : "#d8ffffff"
    implicitWidth: body.childrenRect.width + (boxed ? th.px(pad) * 2 : 0)
    implicitHeight: body.childrenRect.height + (boxed ? th.px(pad) * 2 : 0)
    component On: Txt { color: "#ffffff"; style: Text.Raised; styleColor: "#66000000"; elide: Text.ElideNone }
    Rectangle {
        anchors.fill: parent; visible: w.glass && !w.inside && !w.dressed
        radius: th.corner("widget", th.radius, height); color: Qt.alpha(th.bg, Config.o.widgets.opacity)
        border.width: th.edge; border.color: th.outline
    }
    Loader { active: w.dressed && !w.inside; anchors.fill: parent; sourceComponent: Glass { radius: th.corner("widget", th.radius, height) } }
    Item { id: body; x: w.boxed ? th.px(w.pad) : 0; y: x }
}
