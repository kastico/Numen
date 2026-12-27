import QtQuick
import ".."

// Wireless keyboard charge; hides itself when no keyboard is reporting.
Text {
  id: root

  readonly property var keyboard: Services.keyboardBattery
  readonly property int percent: root.keyboard && root.keyboard.percent !== null && root.keyboard.percent !== undefined
    ? root.keyboard.percent
    : -1
  readonly property bool low: root.percent >= 0 && root.percent <= 20

  visible: root.percent >= 0
  text: root.percent >= 0 ? "󰌌 " + root.percent + "%" : ""
  color: root.low ? Config.color("accent", "#f04a32") : Config.color("foreground", "#ffffff")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 12)
  verticalAlignment: Text.AlignVCenter
}
