pragma Singleton
import QtQuick
import Quickshell
import "colors.js" as C
// Hands out the theme of a surface. A part without a style of its own gets the one of what it sits in, and Theme at the end.
Singleton {
    id: root
    readonly property var styles: C.tidyAll(Config.o.skins.styles)
    property var _made: ({})
    Component { id: maker; Skin {} }
    function has(n: string): bool { const s = styles[n]; if (!s) return false; for (const k in s) return true; return false; }
    function of(name: string): QtObject {
        let n = name;
        while (n) {
            if (has(n)) return _made[n] ?? (_made[n] = maker.createObject(root, { name: n }));
            n = n.includes("/") ? n.slice(0, n.lastIndexOf("/")) : "";
        }
        return Theme;
    }
    // Parts have no slab of their own until they are given one
    function slab(name: string): bool { const s = styles[name]; return !!s && (!!s.colors?.bg || s.opacity !== undefined || Object.keys(C.pick(s)).length > 0); }
}
