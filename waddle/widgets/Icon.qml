import QtQuick
import qs.config
// Material Symbols glyph, by ligature name
Text {
    property string icon: ""
    property real size: 20
    property bool fill: false
    text: icon
    color: th.text
    font.family: "Material Symbols Rounded"
    font.pixelSize: Math.max(1, Math.round(size * th.scale))
    font.variableAxes: ({ FILL: fill ? 1 : 0, wght: 500 })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
}
