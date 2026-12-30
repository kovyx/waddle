import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
// Menus of tray apps, drawn in Waddle's own style. Submenus slide in instead of opening more windows.
Scope {
    id: root
    readonly property QtObject th: Skins.of("menu")
    readonly property var st: TrayMenuState
    Connections { target: Panels; function onCurrentChanged() { if (Panels.current) TrayMenuState.open = false; } }
    LazyLoader {
        active: root.st.open && root.st.item !== null
        PanelWindow {
            id: win
            screen: root.st.screen
            color: "transparent"
            readonly property bool atBottom: Config.o.bar.position === "bottom"
            readonly property int w: th.px(250)
            WlrLayershell.namespace: "waddle-menu"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
            exclusiveZone: 0
            anchors { left: true; top: !atBottom; bottom: atBottom }
            margins { left: Math.max(6, Math.min((screen?.width ?? 1920) - w - 6, root.st.x - w / 2)); top: th.px(6); bottom: th.px(6) }
            implicitWidth: w
            implicitHeight: Math.min(th.px(620), Math.max(th.px(40), list.implicitHeight + th.px(12)))
            property var stack: [root.st.item?.menu ?? null]
            HyprlandFocusGrab { active: Hypr.present; windows: [win, ...Panels.barWindows]; onCleared: TrayMenuState.open = false }
            QsMenuOpener { id: opener; menu: win.stack[win.stack.length - 1] }
            Glass {
                id: box
                anchors.fill: parent; radius: th.corner("menu", th.radiusM, 0); focus: true
                Keys.onEscapePressed: TrayMenuState.open = false
                opacity: 0; scale: Motion.moves ? 0.9 : 1; transformOrigin: win.atBottom ? Item.Bottom : Item.Top
                Component.onCompleted: { opacity = 1; scale = 1; }
                Behavior on opacity { Fade {} }
                Behavior on scale { enabled: Motion.moves; Anim {} }
                Scroll {
                    anchors { fill: parent; margins: th.px(6) }
                    spacing: 1
                    Column {
                        id: list
                        width: parent.width; spacing: 1
                        Tap {
                            visible: win.stack.length > 1
                            width: parent.width; height: th.px(32); flat: true; radius: th.corner("row", th.radiusS, height)
                            onClicked: win.stack = win.stack.slice(0, -1)
                            Icon { icon: "arrow_back"; size: 17; x: th.px(8); anchors.verticalCenter: parent.verticalCenter }
                            Txt { text: "Back"; x: th.px(34); height: parent.height; color: th.sub }
                        }
                        Repeater {
                            model: opener.children
                            Item {
                                id: row
                                required property var modelData
                                width: list.width
                                height: modelData.isSeparator ? th.px(9) : th.px(32)
                                Rectangle { visible: row.modelData.isSeparator; anchors.centerIn: parent; width: parent.width - th.px(16); height: 1; color: th.outline }
                                Tap {
                                    visible: !row.modelData.isSeparator
                                    anchors.fill: parent; flat: true; radius: th.corner("row", th.radiusS, height); enabledTap: row.modelData.enabled
                                    onClicked: {
                                        if (row.modelData.hasChildren) win.stack = [...win.stack, row.modelData];
                                        else { row.modelData.triggered(); TrayMenuState.open = false; }
                                    }
                                    IconImage { visible: row.modelData.icon !== "" && !ck.visible; source: row.modelData.icon; implicitSize: th.px(16); x: th.px(9); anchors.verticalCenter: parent.verticalCenter }
                                    Icon {
                                        id: ck; size: 18; x: th.px(8); anchors.verticalCenter: parent.verticalCenter
                                        visible: row.modelData.buttonType !== QsMenuButtonType.None
                                        fill: row.modelData.checkState === Qt.Checked; color: fill ? th.accent : th.faint
                                        icon: row.modelData.buttonType === QsMenuButtonType.RadioButton ? (fill ? "radio_button_checked" : "radio_button_unchecked") : (fill ? "check_box" : "check_box_outline_blank")
                                    }
                                    Txt { text: row.modelData.text; x: th.px(34); width: parent.width - x - th.px(26); height: parent.height; size: 12.5 }
                                    Icon { visible: row.modelData.hasChildren; icon: "chevron_right"; size: 18; color: th.sub; anchors { right: parent.right; rightMargin: th.px(6); verticalCenter: parent.verticalCenter } }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
