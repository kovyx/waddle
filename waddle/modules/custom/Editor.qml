import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
// The editor of customise mode. The thing itself is on the screen next to it and changes while you drag.
PanelWindow {
    id: win
    // Always readable, whatever is done to everything else
    readonly property Skin th: Skin { name: "#editor"; alone: true; s: ({ mode: Theme.dark ? "dark" : "light", opacity: 0.95, cardOpacity: 0.07, radius: 18, size: Math.max(0.85, Math.min(1.2, Theme.scale)) / Theme.scale, font: "Inter", fontDisplay: "Bebas Neue" }) }
    screen: Panels.screen
    color: "transparent"
    WlrLayershell.namespace: "waddle-custom"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    exclusionMode: ExclusionMode.Normal; exclusiveZone: 0
    anchors { left: !Custom.right; right: Custom.right; top: true; bottom: !Custom.folded }
    margins { left: Theme.gap; right: Theme.gap; top: Theme.gap; bottom: Theme.gap }
    implicitWidth: Custom.folded ? small.width : Theme.px(372)
    implicitHeight: Custom.folded ? small.height : 600
    property bool choosing: false
    readonly property var info: Custom.surfaces.find(s => s.id === Custom.surface) ?? Custom.surfaces[0]
    readonly property bool part: Custom.target.includes("/")

    Rectangle {
        id: small
        visible: Custom.folded; width: sr.implicitWidth + th.px(16); height: th.px(48); radius: th.radius; color: th.glass; border.width: 1; border.color: th.outline
        Row {
            id: sr; anchors.centerIn: parent; spacing: th.px(4)
            IconBtn { icon: "undo"; label: "Undo"; enabledTap: Custom.undos.length > 0; onClicked: Custom.undo() }
            IconBtn { icon: "unfold_more"; label: "Open the editor"; onClicked: Custom.folded = false }
            IconBtn { icon: "check"; label: "Done"; active: true; onClicked: Custom.stop() }
        }
    }
    FocusScope {
        visible: !Custom.folded; anchors.fill: parent; focus: true
        Keys.onEscapePressed: Custom.stop()
        Shortcut { sequence: "Ctrl+Z"; onActivated: Custom.undo() }
        Shortcut { sequences: ["Ctrl+Shift+Z", "Ctrl+Y"]; onActivated: Custom.redo() }
        Rectangle { anchors.fill: parent; radius: th.radius; color: th.glass; border.width: 1; border.color: th.outline }
        opacity: 0; Component.onCompleted: { opacity = 1; Wall.scanned || Wall.scan(); } Behavior on opacity { Fade { duration: Motion.normal } }

        // --- head
        Column {
            id: head
            x: th.px(12); y: th.px(10); width: parent.width - x * 2; spacing: th.px(8)
            Item {
                width: parent.width; height: th.px(36)
                Txt { text: "Customise"; display: true; size: 27; height: parent.height; x: th.px(4) }
                Row {
                    anchors.right: parent.right; spacing: th.px(3)
                    component B: IconBtn { size: 34; iconSize: 19; flat: true }
                    B { icon: "undo"; label: "Undo"; enabledTap: Custom.changed; onClicked: Custom.undo() }
                    B { icon: "redo"; label: "Redo"; enabledTap: Custom.redos.length > 0; onClicked: Custom.redo() }
                    B { icon: Custom.right ? "dock_to_right" : "dock_to_left"; label: "Other side"; onClicked: Custom.right = !Custom.right }
                    B { icon: "unfold_less"; label: "Fold away"; onClicked: Custom.folded = true }
                    Btn { height: th.px(34); text: "Done"; primary: true; onClicked: Custom.stop() }
                }
            }
            Tap {
                kind: ""; width: parent.width; height: th.px(46); radius: th.radiusM; onClicked: win.choosing = !win.choosing
                Icon { id: si; x: th.px(12); height: parent.height; icon: win.info.icon; size: 22; color: th.accent }
                Column { x: th.px(46); width: parent.width - th.px(84); anchors.verticalCenter: parent.verticalCenter
                    Txt { width: parent.width; text: Custom.title(Custom.target); size: 14; font.weight: Font.Bold }
                    Txt { width: parent.width; text: win.part ? "Part of " + win.info.name.toLowerCase() : Custom.all ? "Anything without a style of its own" : "Click anything on the screen to pick it"; size: 11; color: th.sub } }
                Icon { icon: "expand_more"; size: 20; rotation: win.choosing ? 180 : 0; Behavior on rotation { Anim {} } anchors { right: parent.right; rightMargin: th.px(12); verticalCenter: parent.verticalCenter } }
            }
            // parts of it
            Flickable {
                id: strip
                visible: Custom.parts.length > 0 && !win.choosing; width: parent.width; height: th.px(28); contentWidth: pr.implicitWidth; clip: true; flickableDirection: Flickable.HorizontalFlick; boundsBehavior: Flickable.StopAtBounds
                WheelHandler { onWheel: e => strip.contentX = Math.max(0, Math.min(Math.max(0, strip.contentWidth - strip.width), strip.contentX - e.angleDelta.y - e.angleDelta.x)) }
                Row {
                    id: pr; spacing: th.px(4)
                    Repeater {
                        model: [Custom.surface, ...Custom.parts]
                        Tap { id: pc; required property string modelData; required property int index; kind: ""; width: pt.implicitWidth + th.px(18); height: th.px(28); radius: th.radiusS; active: Custom.target === modelData; onClicked: Custom.pick(modelData, "")
                            Txt { id: pt; anchors.centerIn: parent; text: pc.index ? Custom.title(pc.modelData) : "All of it"; size: 11.5; elide: Text.ElideNone; font.weight: Skins.has(pc.modelData) ? Font.Bold : Font.Medium; color: pc.ink } }
                    }
                }
            }
            Segments { id: tabs; visible: !win.choosing; anchors.horizontalCenter: parent.horizontalCenter; options: [{ v: "look", t: "Look", icon: "palette" }, { v: "layout", t: "Layout", icon: "dashboard_customize" }, { v: "parts", t: "Buttons etc.", icon: "smart_button" }]; value: Custom.tab; onPicked: v => Custom.tab = v }
        }
        // --- choose a surface
        Scroll {
            visible: win.choosing
            anchors { fill: parent; topMargin: head.y + head.height + th.px(8); leftMargin: th.px(12); rightMargin: th.px(12); bottomMargin: th.px(12) }
            Flow {
                id: cf
                width: parent.width; spacing: th.px(5)
                Repeater {
                    model: Custom.surfaces
                    Tap { id: sc; required property var modelData; kind: ""; width: (cf.width - cf.spacing) / 2 - 0.1; height: th.px(40); radius: th.radiusS; active: Custom.surface === modelData.id; onClicked: { win.choosing = false; Custom.pick(modelData.id, ""); }
                        Icon { x: th.px(10); height: parent.height; icon: sc.modelData.icon; size: 19; color: sc.ink; fill: sc.active }
                        Txt { x: th.px(37); width: parent.width - x - th.px(16); height: parent.height; text: sc.modelData.name; size: 12; font.weight: Font.Medium; color: sc.ink }
                        Rectangle { visible: Skins.has(sc.modelData.id); width: th.px(7); height: width; radius: width / 2; color: sc.active ? th.accentInk : th.accent; anchors { right: parent.right; rightMargin: th.px(9); verticalCenter: parent.verticalCenter } } }
                }
            }
        }
        // --- pages
        Scroll {
            id: body
            visible: !win.choosing; spacing: th.px(4)
            anchors { fill: parent; topMargin: head.y + head.height + th.px(8); leftMargin: th.px(12); rightMargin: th.px(12); bottomMargin: foot.height + th.px(16) }
            Loader { width: parent.width; source: Custom.tab === "look" ? "PLook.qml" : Custom.tab === "layout" ? "PLayout.qml" : "PParts.qml"; onLoaded: body.contentY = 0 }
        }
        // --- foot
        Column {
            id: foot
            visible: !win.choosing
            x: th.px(12); y: parent.height - height - th.px(10); width: parent.width - x * 2; spacing: th.px(6)
            property bool naming: false
            Row {
                visible: foot.naming; spacing: th.px(6)
                Field { id: nm; width: foot.width - th.px(92); height: th.px(34); icon: "styler"; placeholder: "Name of your look"; onAccepted: t => sv.clicked(null); onVisibleChanged: if (visible) input.forceActiveFocus() }
                Btn { id: sv; height: th.px(34); width: th.px(86); text: "Save"; primary: true; enabledTap: nm.text.trim() !== ""; onClicked: { Looks.save(nm.text); nm.text = ""; foot.naming = false; } }
            }
            Row {
                spacing: th.px(5)
                readonly property real w: (foot.width - spacing * 4) / 5 - 0.1
                component F: Tap { id: ft; property string icon; property string t; kind: ""; width: parent.w; height: th.px(46); radius: th.radiusS; Icon { icon: ft.icon; size: 18; color: ft.ink; anchors.horizontalCenter: parent.horizontalCenter; y: th.px(6) } Txt { text: ft.t; size: 10.5; color: ft.ink; width: parent.width; horizontalAlignment: Text.AlignHCenter; y: th.px(27) } }
                F { icon: "casino"; t: "Surprise me"; onClicked: Custom.luck() }
                F { icon: "content_copy"; t: "Copy style"; onClicked: Custom.copy() }
                F { icon: "content_paste"; t: "Paste"; enabledTap: Custom.copied !== ""; onClicked: Custom.paste() }
                F { icon: "bookmark_add"; t: "Save look"; onClicked: foot.naming = !foot.naming }
                F { icon: "restart_alt"; t: "Reset this"; enabledTap: Custom.touched; onClicked: Custom.clear() }
            }
        }
    }
}
