import QtQuick
import qs.config
import qs.services
import qs.modules.bar
Simple { shownInBar: Timers.any; icon: Timers.counting ? "hourglass" : Timers.phase === "rest" ? "coffee" : Timers.paused ? "pause" : "timer"; tone: Timers.phase === "rest" && !Timers.counting ? th.good : th.accent; label: Timers.label; showLabel: true; tip: Timers.counting ? Timers.countName || "Timer" : "Round " + Timers.round + (Timers.paused ? ", paused" : "") + ". Middle click pauses"; onClicked: Panels.toggle("dash", -1, bar.screen, "time"); onMiddleClicked: Timers.pause(); onRightClicked: Timers.skip() }
