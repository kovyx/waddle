import QtQuick
import qs.config
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    Group {
        title: "Everything at once"
        OptSlide { title: "Base radius"; desc: "Parts on auto follow this one"; path: "appearance.radius"; words: "corner round square"; to: 32; unit: " px" }
        Opt {
            title: "Set all of them"; desc: "Then change the odd ones out below"; words: "corner round square reset"
            Row { spacing: th.px(6); Btn { text: "Square"; icon: "square"; onClicked: Corners.all(0) } Btn { text: "Round"; icon: "circle"; onClicked: Corners.all(999) } Btn { text: "Auto"; icon: "undo"; onClicked: Config.resetSection("corners") } }
        }
    }
    Repeater {
        model: Corners.groups
        Group {
            id: gr
            required property var modelData
            title: modelData.title
            Repeater { model: gr.modelData.items; OptCorner { required property var modelData; key: modelData.id; title: modelData.name; desc: modelData.desc; big: modelData.big } }
        }
    }
}
