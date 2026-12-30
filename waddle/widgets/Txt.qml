import QtQuick
import qs.config
Text {
    property real size: 13
    property bool mono: false
    property bool display: false
    color: th.text
    font.family: display ? th.fontDisplay : mono ? th.fontMono : th.fontUi
    font.pixelSize: Math.max(1, Math.round(size * th.scale * th.textScale))
    font.letterSpacing: th.letter
    font.capitalization: th.caps ? Font.AllUppercase : Font.MixedCase
    verticalAlignment: Text.AlignVCenter
    renderType: font.pixelSize > 90 ? Text.CurveRendering : Text.QtRendering      // smooth outlines for giant clock digits
    elide: Text.ElideRight
    textFormat: Text.PlainText
}
