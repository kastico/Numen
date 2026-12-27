import QtQuick
import "."

// Peripheral battery readout for the bar: icon-only by default, percent when
// the user switches it in the battery popup. Click opens the shared popup.
BarButton {
  id: root

  property var reading: null
  property string device: ""
  property string icon: ""

  readonly property int percent: root.reading && root.reading.percent !== null && root.reading.percent !== undefined
    ? root.reading.percent
    : -1
  readonly property bool charging: root.reading !== null && root.reading !== undefined && root.reading.charging === true
  readonly property bool percentMode: Config.value(Config.battery, root.device, "icon") === "percent"
  readonly property bool critical: !root.charging && root.percent >= 0 && root.percent <= 15
  readonly property bool low: !root.charging && root.percent > 15 && root.percent <= 30
  readonly property string levelIcon: root.charging ? "󰂄"
    : root.percent >= 60 ? "󰁹"
    : root.percent > 20 ? "󰁻"
    : "󰂃"

  visible: root.percent >= 0
  active: root.ui && root.ui.popup === "battery"
  glyph: root.percent < 0 ? ""
    : root.percentMode ? root.icon + " " + root.percent + "%" + (root.charging ? " 󰂄" : "")
    : root.icon + " " + root.levelIcon
  textColor: root.critical ? Config.color("urgent", "#e05a3a")
    : root.low ? Config.color("warning", "#c9893f")
    : Config.color("foreground", "#ffffff")
  onClicked: root.togglePopup("battery")
}
