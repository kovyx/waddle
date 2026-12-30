import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    width: parent?.width ?? 0
    Group {
        title: "Launcher"
        OptPick { title: "Position"; path: "launcher.position"; options: [{ v: "center", t: "Centre" }, { v: "bar", t: "At the bar" }] }
        OptSlide { title: "Width"; path: "launcher.width"; from: 420; to: 1000; step: 10; unit: " px" }
        OptSlide { title: "Visible rows"; path: "launcher.visibleRows"; from: 3; to: 12 }
        OptToggle { title: "Often used apps first"; path: "launcher.frecency"; words: "frecency history" }
        OptToggle { title: "Descriptions"; path: "launcher.descriptions" }
        OptText { title: "Folder for file search"; desc: "Type ~ in the launcher, or press Super+S"; path: "launcher.files"; words: "find files" }
        OptToggle { title: "Do sums right in the search"; path: "launcher.inlineCalc"; words: "calculator" }
        OptText { title: "Terminal"; path: "launcher.terminal" }
        OptText { title: "Web search"; desc: "%s becomes what you typed"; path: "launcher.search"; wide: 290; ok: t => t.includes("%s") }
        Opt { title: "Forget app usage"; words: "clear history"; Btn { text: "Forget"; onClicked: Store.s.usage = ({}) } }
    }
    Group {
        title: "Clipboard"
        OptToggle { title: "Keep clipboard history"; desc: Clip.available ? "Stored by cliphist on this computer only" : "Needs cliphist and wl-clipboard"; path: "launcher.clipboardHistory" }
        OptSlide { title: "Entries to show"; path: "launcher.clipboardItems"; from: 20; to: 500; step: 10 }
        Opt { title: "Wipe the history"; words: "clear delete clipboard"; Btn { property bool sure: false; danger: sure; text: sure ? "Really wipe" : "Wipe"; onClicked: { if (sure) Clip.wipe(); sure = !sure; } } }
    }
}
