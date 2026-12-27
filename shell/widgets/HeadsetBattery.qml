import QtQuick
import ".."

// Wireless headset charge; hides itself when no headset is reporting.
Text {
  id: root

  readonly property var headset: Services.headsetBattery
  readonly property int percent: root.headset && root.headset.percent !== null && root.headset.percent !== undefined
    ? root.headset.percent
    : -1
  readonly property bool charging: root.headset && root.headset.charging === true
  readonly property bool critical: !root.charging && root.percent >= 0 && root.percent <= 15
  readonly property bool low: !root.charging && root.percent > 15 && root.percent <= 30

  visible: root.percent >= 0
  text: root.percent >= 0 ? "󰋋 " + root.percent + "%" + (root.charging ? " 󰂄" : "") : ""
  color: root.critical ? Config.color("urgent", "#e05a3a")
    : root.low ? Config.color("warning", "#c9893f")
    : Config.color("foreground", "#ffffff")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 12)
  verticalAlignment: Text.AlignVCenter
}
