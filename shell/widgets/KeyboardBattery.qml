import QtQuick
import ".."

// Wireless keyboard charge; hides itself when no keyboard is reporting.
Text {
  id: root

  readonly property var keyboard: Services.keyboardBattery
  readonly property int percent: root.keyboard && root.keyboard.percent !== null && root.keyboard.percent !== undefined
    ? root.keyboard.percent
    : -1
  readonly property bool charging: root.keyboard && root.keyboard.charging === true
  readonly property bool critical: !root.charging && root.percent >= 0 && root.percent <= 15
  readonly property bool low: !root.charging && root.percent > 15 && root.percent <= 30

  visible: root.percent >= 0
  text: root.percent >= 0 ? "󰌌 " + root.percent + "%" + (root.charging ? " 󰂄" : "") : ""
  color: root.critical ? Config.color("urgent", "#e05a3a")
    : root.low ? Config.color("warning", "#c9893f")
    : Config.color("foreground", "#ffffff")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 12)
  verticalAlignment: Text.AlignVCenter
}
