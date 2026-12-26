import QtQuick
import ".."

// Wireless mouse charge; hides itself when no mouse is reporting.
Text {
  id: root

  readonly property var mouse: Services.mouseBattery
  readonly property int percent: root.mouse && root.mouse.percent !== null && root.mouse.percent !== undefined
    ? root.mouse.percent
    : -1
  readonly property bool low: root.percent >= 0 && root.percent <= 20

  visible: root.percent >= 0
  text: root.percent >= 0 ? "󰍽 " + root.percent + "%" : ""
  color: root.low ? Config.color("accent", "#f04a32") : Config.color("foreground", "#ffffff")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 12)
  verticalAlignment: Text.AlignVCenter
}
