import QtQuick
import ".."

// Wireless headset charge; hides itself when no headset is reporting.
Text {
  id: root

  readonly property var headset: Services.headsetBattery
  readonly property int percent: root.headset && root.headset.percent !== null && root.headset.percent !== undefined
    ? root.headset.percent
    : -1
  readonly property bool low: root.percent >= 0 && root.percent <= 20

  visible: root.percent >= 0
  text: root.percent >= 0 ? "󰋋 " + root.percent + "%" : ""
  color: root.low ? Config.color("accent", "#f04a32") : Config.color("foreground", "#ffffff")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 12)
  verticalAlignment: Text.AlignVCenter
}
