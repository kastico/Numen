import QtQuick
import Quickshell.Services.UPower
import ".."

Text {
  id: root

  readonly property var device: UPower.displayDevice

  text: root.device ? Math.round(root.device.percentage * 100) + "%" : ""
  color: Config.color("foreground", "#e0e0e0")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 11)
  verticalAlignment: Text.AlignVCenter
}
