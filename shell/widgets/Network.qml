import QtQuick
import Quickshell.Networking
import ".."

Text {
  id: root

  readonly property bool online: Networking.connectivity === NetworkConnectivity.Full

  text: root.online ? "\uf1eb" : "\uf00d"
  color: root.online ? Config.color("foreground", "#ffffff") : Config.color("muted", "#9a9a9a")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 12)
  verticalAlignment: Text.AlignVCenter
}
