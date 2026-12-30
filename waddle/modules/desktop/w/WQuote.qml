import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
DW {
    id: w
    glass: false
    readonly property var lines: ["It works on my machine. My machine is a penguin.", "There is no place like 127.0.0.1.", "Read the wiki. Then read it again.", "Have you tried not touching it?", "One more config file and it will be perfect.", "Backups are for people who update on Fridays.", "The bug was in the other terminal.", "Life is short. Alias it.", "Sleep is just suspend for humans.", "Everything is a file. Even your problems.", "Tabs or spaces? Yes.", "Rolling release, rolling eyes.", "Today is a good day to clean your Downloads folder.", "If it compiles, ship it. If it ships, sail it.", "You can’t rm your past, but you can commit to better.", "Drink some water. That is an order from root.", "Penguins don’t have deadlines.", "Reboot and pretend nothing happened.", "Done is better than riced. Almost.", "Stay hydrated, stay updated."]
    readonly property string line: lines[(Clock.now.getDate() * 7 + Clock.now.getHours()) % lines.length]
    DW.On { width: Math.min(implicitWidth, th.px(w.style ? 340 : 480)); text: w.line; wrapMode: Text.Wrap; display: w.style === 0; size: w.style ? 17 : 44; lineHeight: w.style ? 1.1 : 0.92; font.weight: w.style ? Font.DemiBold : Font.Normal }
}
