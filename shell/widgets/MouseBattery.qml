import QtQuick
import ".."

// Wireless mouse charge as a three-step icon (full / middle / almost empty);
// hides itself when no mouse is reporting. The G305 only reports coarse steps.
Text {
  id: root

  readonly property var mouse: Services.mouseBattery
  readonly property int percent: root.mouse && root.mouse.percent !== null && root.mouse.percent !== undefined
    ? root.mouse.percent
    : -1
  readonly property bool charging: root.mouse && root.mouse.charging === true
  readonly property bool critical: !root.charging && root.percent >= 0 && root.percent <= 15
  readonly property bool low: !root.charging && root.percent > 15 && root.percent <= 30
  readonly property string levelIcon: root.charging ? "󰂄"
    : root.percent >= 60 ? "󰁹"
    : root.percent > 20 ? "󰁻"
    : "󰂃"

  visible: root.percent >= 0
  text: root.percent >= 0 ? "󰍽 " + root.levelIcon : ""
  color: root.critical ? Config.color("urgent", "#e05a3a")
    : root.low ? Config.color("warning", "#c9893f")
    : Config.color("foreground", "#ffffff")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 12)
  verticalAlignment: Text.AlignVCenter
}
