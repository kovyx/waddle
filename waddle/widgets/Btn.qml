import QtQuick
import qs.config
Tap {
    id: b
    kind: "button"
    property string text: ""
    property string icon: ""
    property bool primary: false
    property bool danger: false
    active: primary || danger
    activeColor: danger ? th.bad : th.accent
    onColor: danger ? th.bad : look.on ?? activeColor
    readonly property color paint: danger ? th.badInk : ink
    implicitWidth: row.implicitWidth + th.px(28)
    implicitHeight: th.px(36)
    radius: th.corner("button", th.radiusM, height)
    Accessible.role: Accessible.Button
    Accessible.name: text
    Row {
        id: row
        anchors.centerIn: parent
        spacing: th.px(6)
        Icon { visible: b.icon !== ""; icon: b.icon; size: 18; color: b.paint; fill: true; anchors.verticalCenter: parent.verticalCenter }
        Txt { visible: b.text !== ""; text: b.text; color: b.paint; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
    }
}
