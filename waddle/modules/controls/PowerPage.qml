import QtQuick
import qs.config
import qs.services
import qs.widgets
Item {
    implicitHeight: c.implicitHeight
    Column {
        id: c
        width: parent.width; spacing: th.px(12)
        Rectangle {
            visible: Power.hasBattery
            width: parent.width; height: th.px(128); radius: th.corner("card", th.radiusM, height); color: th.card
            Ring { id: ring; x: th.px(18); anchors.verticalCenter: parent.verticalCenter; width: th.px(92); height: width; thickness: 9; value: Power.level; tone: Power.low ? th.bad : Power.plugged ? th.good : th.accent; Row { anchors.centerIn: parent; Txt { text: Math.round(Power.level * 100); display: true; size: 34 } Txt { text: "%"; display: true; size: 17; color: th.sub } } }
            Column {
                anchors { left: ring.right; leftMargin: th.px(18); right: parent.right; verticalCenter: parent.verticalCenter } spacing: th.px(3)
                Txt { text: Power.state; size: 16; font.weight: Font.Bold }
                Txt { visible: text !== ""; text: Power.time; color: th.sub }
                Txt { visible: Power.hasBattery && Power.bat.changeRate > 0.1; text: Power.hasBattery ? Power.bat.changeRate.toFixed(1) + " W" : ""; color: th.sub; size: 12 }
            }
        }
        Column {
            visible: Power.profilesAvailable
            width: parent.width; spacing: th.px(2)
            Repeater {
                model: Power.profiles
                Row2 { required property var modelData; icon: modelData.icon; title: modelData.t; on: Power.profile === modelData.v; sub: modelData.v === 0 ? "Longest battery life" : modelData.v === 1 ? "The sensible one" : "Fans go brrr"; onClicked: Power.setProfile(modelData.v) }
            }
        }
        Row2 { icon: "coffee"; title: "Keep the screen awake"; sub: "No locking, dimming or sleep"; on: Idle.caffeine; onClicked: Idle.toggleCaffeine(); side: Toggle { checked: Idle.caffeine; onToggled: Idle.toggleCaffeine() } }
    }
}
