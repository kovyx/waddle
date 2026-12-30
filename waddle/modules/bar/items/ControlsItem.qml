import QtQuick
import qs.services
import qs.modules.bar
Simple {
    icon: "tune"; tip: "Control centre"
    lit: Panels.current === "controls" && !Panels.arg && Panels.screen === bar?.screen
    onClicked: Panels.toggle("controls", centerX(), bar.screen, "")
    onRightClicked: Panels.settings("look")
}
