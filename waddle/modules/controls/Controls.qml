import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
Panel {
    id: win
    name: "controls"
    align: "right"
    grabKeys: page === "wifi"
    boxWidth: th.px(400)
    maxHeight: th.px(900)
    property string page: Panels.arg ?? ""
    Connections { target: Panels; function onArgChanged() { if (win.wanted) win.page = Panels.arg ?? ""; } }
    readonly property var titles: ({ wifi: "Wi-Fi", bluetooth: "Bluetooth", audio: "Sound", power: "Power" })
    boxHeight: page ? sub.implicitHeight + th.px(92) : home.contentHeight
    Component.onCompleted: Stats.refreshUptime()

    readonly property var o: Config.o.parts
    readonly property var kit: ({ me, tiles, shortcuts, sliders, music, line, space })
    function guest(id: string): Component { return id.startsWith("w:") ? visitor : null; }
    Component { id: visitor; Guest {} }
    Component {
        id: me
        Block {
            id: meB
            part: "controls/me"; order: 0
            Item {
                width: parent.width; height: Math.max(th.px(44), hd.implicitHeight)
                Tux { id: tux; size: 42; visible: Theme.a.penguin; mood: Power.low ? "dizzy" : "awake"; anchors.verticalCenter: parent.verticalCenter; TapHandler { onTapped: tux.waddle() } }
                Column {
                    x: Theme.a.penguin ? th.px(52) : 0; width: parent.width - x - hd.width - th.px(6); anchors.verticalCenter: parent.verticalCenter
                    Txt { width: parent.width; text: Quickshell.env("USER") ?? "you"; size: 15; font.weight: Font.Bold }
                    Txt { width: parent.width; text: "Up " + Stats.uptimeText; size: 11.5; color: th.sub }
                }
                Quicks { id: hd; path: "parts.head"; anchors { right: parent.right; verticalCenter: parent.verticalCenter } width: Math.min(implicitRow, meB.width * 0.62); readonly property real implicitRow: ids.length * (th.px(36) + spacing) - spacing + 1 }
            }
        }
    }
    Component {
        id: tiles
        Block {
            part: "controls/tiles"; still: true
            Flow {
                id: grid
                width: parent.width; spacing: th.px(8)
                readonly property var ids: Config.list(win.o.tiles).filter(i => Quick.get(i)?.show)
                readonly property int columns: Math.max(1, win.o.tileColumns)
                move: Transition { enabled: Motion.moves; Anim { properties: "x,y"; duration: Motion.slow; easing.type: Easing.OutCubic } }
                Repeater { model: ScriptModel { values: grid.ids } Tile { order: 1 + index; width: Math.floor((grid.width + grid.spacing) / grid.columns * span - grid.spacing - 0.01); onMore: p => win.page = p } }
            }
        }
    }
    Component { id: shortcuts; Block { part: "controls/shortcuts"; order: 7; Quicks { path: "parts.shortcuts"; fit: true; size: 46; width: parent.width } } }
    Component {
        id: sliders
        Block {
            part: "controls/sliders"; order: 8
            Column {
                width: parent.width; spacing: th.px(8)
                Row {
                    width: parent.width; spacing: th.px(8); visible: Audio.ready
                    Slide { width: parent.width - ab.width - parent.spacing; thick: true; icon: Audio.icon; dim: Audio.muted; to: Audio.top; value: Audio.volume; onMoved: v => Audio.setVolume(v); onIconClicked: Audio.toggleMute() }
                    IconBtn { id: ab; size: 44; icon: "instant_mix"; label: "Sound settings"; anchors.verticalCenter: parent.verticalCenter; onClicked: win.page = "audio" }
                }
                Slide { visible: Brightness.available; width: parent.width; thick: true; icon: Brightness.icon; from: 0.01; value: Brightness.value; tone: th.accent2; onMoved: v => Brightness.set(v) }
            }
        }
    }
    Component {
        id: music
        Block {
            part: "controls/music"; order: 9; here: Media.active || Custom.on
            Rectangle {
                width: parent.width; height: th.px(66); radius: th.corner("card", th.radiusM, height); color: th.card
                ClippingRectangle { id: art; x: th.px(9); width: th.px(48); height: width; radius: th.corner("albumArt", th.radiusS, width); anchors.verticalCenter: parent.verticalCenter; color: th.accentDim; Icon { anchors.centerIn: parent; icon: "music_note"; size: 24 } Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(96, 96); fillMode: Image.PreserveAspectCrop; asynchronous: true } }
                Column {
                    anchors { left: art.right; leftMargin: th.px(11); right: btns.left; rightMargin: th.px(6); verticalCenter: parent.verticalCenter }
                    Txt { width: parent.width; text: Media.active ? Media.title : "Your music goes here"; font.weight: Font.DemiBold }
                    Txt { width: parent.width; text: Media.artist; size: 11.5; color: th.sub }
                }
                Row {
                    id: btns; anchors { right: parent.right; rightMargin: th.px(9); verticalCenter: parent.verticalCenter } spacing: th.px(2)
                    IconBtn { flat: true; size: 32; icon: "skip_previous"; fill: true; enabledTap: Media.player?.canGoPrevious ?? false; onClicked: Media.prev() }
                    IconBtn { size: 36; icon: Media.playing ? "pause" : "play_arrow"; fill: true; onClicked: Media.toggle() }
                    IconBtn { flat: true; size: 32; icon: "skip_next"; fill: true; enabledTap: Media.player?.canGoNext ?? false; onClicked: Media.next() }
                }
            }
        }
    }
    Component { id: line; Block { part: "controls/line"; Item { width: parent.width; height: th.px(3); Rectangle { width: parent.width; height: 1; anchors.centerIn: parent; color: th.outline } } } }
    Component { id: space; Block { part: "controls/space"; Item { width: parent.width; height: th.px(18) } } }

    Flickable {
        id: home
        anchors.fill: parent; clip: contentHeight > height + 1; boundsBehavior: Flickable.StopAtBounds
        contentHeight: blocks.implicitHeight + th.px(win.o.inset) * 2; interactive: contentHeight > height + 1
        visible: opacity > 0
        opacity: win.page ? 0 : 1; Behavior on opacity { Fade {} }
        transform: Translate { x: win.page && Motion.moves ? -th.px(60) : 0; Behavior on x { enabled: Motion.moves; Anim { easing.type: Easing.OutCubic } } }
        WheelScroll { flick: home }
        Blocks { id: blocks; x: th.px(win.o.inset); y: x; width: home.width - x * 2; spacing: th.px(win.o.gap); path: "parts.controls"; base: "controls"; kit: win.kit; other: win.guest }
        ScrollMark { flick: home }
    }

    Item {
        id: sub
        anchors.fill: parent
        visible: opacity > 0
        opacity: win.page ? 1 : 0; Behavior on opacity { Fade {} }
        transform: Translate { x: win.page || !Motion.moves ? 0 : th.px(60); Behavior on x { enabled: Motion.moves; Anim { easing.type: Easing.OutCubic } } }
        implicitHeight: pl.item ? pl.item.implicitHeight : 0
        IconBtn { id: bk; x: th.px(13); y: th.px(13); icon: "arrow_back"; label: "Back"; onClicked: win.page = "" }
        Txt { x: bk.x + bk.width + th.px(12); y: bk.y; height: bk.height; text: win.titles[win.page] ?? ""; display: true; size: 24 }
        Loader {
            id: extra
            anchors { right: parent.right; rightMargin: th.px(15); verticalCenter: bk.verticalCenter }
            sourceComponent: win.page === "wifi" ? wt : win.page === "bluetooth" ? bt : null
            Component { id: wt; Toggle { checked: Net.wifiOn; onToggled: on => Net.setWifi(on) } }
            Component { id: bt; Toggle { checked: Bt.on; available: Bt.available; onToggled: Bt.toggle() } }
        }
        Loader {
            id: pl
            x: th.px(13); y: th.px(62); width: parent.width - x * 2; height: parent.height - y - th.px(13)
            property string last: ""
            source: win.page === "wifi" ? "Wifi.qml" : win.page === "bluetooth" ? "BtPage.qml" : win.page === "audio" ? "AudioPage.qml" : win.page === "power" ? "PowerPage.qml" : ""
        }
    }
}
