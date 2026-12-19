import QtQuick
import Quickshell
import Quickshell.Bluetooth
import ".."

Text {
  id: root

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool powered: adapter !== null && adapter.enabled

  text: "\uf293"
  color: root.powered ? Config.color("foreground", "#ffffff") : Config.color("muted", "#9a9a9a")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 12)
  verticalAlignment: Text.AlignVCenter

  MouseArea {
    anchors.fill: parent
    onClicked: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
  }
}
