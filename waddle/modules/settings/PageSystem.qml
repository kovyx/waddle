import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var s: Config.o.system
    property string note: ""
    Group {
        title: "Screenshots"
        OptText { title: "Folder"; path: "screenshot.folder" }
        OptToggle { title: "Save to the folder"; path: "screenshot.save" }
        OptToggle { title: "Copy to the clipboard"; path: "screenshot.copy" }
        OptToggle { title: "Include the pointer"; path: "screenshot.cursor"; words: "cursor mouse" }
        OptToggle { title: "Tell me when it is done"; path: "screenshot.notify" }
        OptText { title: "Editor"; path: "screenshot.editor"; words: "swappy satty" }
    }
    Group {
        title: "Apps"
        OptPick { title: "Terminal colours"; desc: "For kitty. First time: run  waddle kitty on"; path: "system.terminal"; words: "kitty matugen theme wallpaper"; options: [{ v: "follow", t: "Like Waddle" }, { v: "dark", t: "Always dark" }, { v: "off", t: "Off" }] }
    }
    Group {
        title: "Under the hood"
        OptToggle { title: "Ask for passwords (polkit)"; desc: "Waddle's own dialog when an app needs admin rights"; path: "system.polkit" }
        OptToggle { title: "Keep panels in memory"; desc: "Panels open a bit quicker, but use more memory"; path: "system.keepWarm"; words: "performance ram" }
        OptText { title: "Icon theme"; desc: "Needs a restart: waddle restart"; path: "system.iconTheme" }
        OptText { title: "Colour hook"; desc: "Runs when colours change, with the colour file as $1"; path: "system.colorHook"; wide: 260 }
    }
    Group {
        title: "Backup"
        Opt {
            title: "Export"; desc: "To a file, or to the clipboard"; words: "backup save share"
            Row { spacing: th.px(6); Btn { text: "Copy"; icon: "content_copy"; onClicked: { Quickshell.clipboardText = Config.exportText(); pg.note = "Copied to the clipboard"; } } Btn { text: "Save"; icon: "save"; primary: true; onClicked: { out.path = Config.expand(file.text); out.setText(Config.exportText()); } } }
        }
        Opt {
            title: "Import"; desc: "Unknown or broken settings are skipped"; words: "restore load"
            Row { spacing: th.px(6); Btn { text: "Paste"; icon: "content_paste"; onClicked: pg.take(Quickshell.clipboardText) } Btn { text: "Load"; icon: "folder_open"; onClicked: { inp.path = ""; inp.path = Config.expand(file.text); } } }
        }
        Opt { title: "File"; words: "export import path"; Field { id: file; width: th.px(290); text: "~/waddle-settings.json"; mono: true } }
        Opt { title: "Reset everything"; desc: "All settings go back to the defaults. Export first if unsure"; words: "default"; Btn { property bool sure: false; danger: sure; text: sure ? "Really reset" : "Reset"; onClicked: { if (sure) { Config.resetAll(); pg.note = "Back to the defaults"; } sure = !sure; } } }
        Opt { visible: height > 0 && pg.note !== ""; title: pg.note; words: "" }
    }
    Group {
        title: "About"
        Opt { title: "Waddle"; desc: "Settings: " + Config.file + "\nQuickshell on Hyprland. Tux after the original by Larry Ewing (lewing@isc.tamu.edu, The GIMP)"; words: "version credits"; Tux { id: tx; size: 56; TapHandler { onTapped: tx.hop() } } }
    }
    function take(text: string): void { const n = Config.importText(text); note = n < 0 ? "That is not a Waddle settings file" : n + " settings loaded"; }
    FileView { id: out; preload: false; printErrors: false; onSaved: pg.note = "Saved to " + path; onSaveFailed: pg.note = "Could not write " + path }
    FileView { id: inp; printErrors: false; onLoaded: pg.take(text()); onLoadFailed: if (path) pg.note = "Could not read " + path }
}
