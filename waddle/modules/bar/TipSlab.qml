import QtQuick
import qs.config
import qs.widgets
// Background of a tooltip
Glass { look: th.look; radius: th.corner("tooltip", th.px(10), height); color: fancy ? "transparent" : Skins.has("tooltip") ? th.glass : th.raised; border.width: fancy ? 0 : 1; sheen: false }
