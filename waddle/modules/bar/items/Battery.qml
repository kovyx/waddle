import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    shownInBar: Power.hasBattery
    tip: [Power.state, Power.time].filter(x => x).join(" · ") + " · " + Math.round(Power.level * 100) + "%"
    lit: Panels.current === "controls" && Panels.arg === "power" && Panels.screen === bar?.screen
    onClicked: Panels.toggle("controls", centerX(), bar.screen, "power")
    readonly property color tone: Power.charging || Power.plugged ? th.good : Power.low ? th.bad : Power.level < 0.3 ? th.warn : lit ? th.accentInk : th.text
    Item {
        anchors.verticalCenter: parent.verticalCenter
        width: th.px(Power.plugged && Power.level > 0.99 && Config.o.bar.batteryPercent ? 42 : 36); height: th.px(18)
        Rectangle {
            id: shell
            width: parent.width - th.px(3); height: parent.height; radius: th.corner("battery", th.px(6), height); color: Qt.alpha(it.tone, 0.28)
            Rectangle {
                width: Math.max(th.px(6), parent.width * Power.level); height: parent.height; radius: parent.radius; color: it.tone
                Behavior on width { enabled: Motion.on; Fade { duration: Motion.slow } }
                Behavior on color { CFade {} }
            }
            Row {
                anchors.centerIn: parent
                Icon { visible: Power.plugged; icon: "bolt"; fill: true; size: 12; color: th.bg; anchors.verticalCenter: parent.verticalCenter }
                Txt { visible: Config.o.bar.batteryPercent; text: Math.round(Power.level * 100); size: 11.5; font.weight: Font.Bold; color: Power.level > 0.55 ? th.bg : th.text }
            }
        }
        Rectangle { x: parent.width - th.px(2); anchors.verticalCenter: parent.verticalCenter; width: th.px(2); height: th.px(7); radius: th.corner("marks", 1, width); color: Qt.alpha(it.tone, 0.6) }
    }
}
