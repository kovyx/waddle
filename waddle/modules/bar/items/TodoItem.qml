import qs.services
import qs.modules.bar
Simple { icon: "checklist"; label: Notes.open || ""; showLabel: true; tip: Notes.open ? Notes.tasks.filter(t => !t.done).slice(0, 5).map(t => t.text).join("  ·  ") : "Nothing to do"; onClicked: Panels.toggle("dash", -1, bar.screen, "notes") }
