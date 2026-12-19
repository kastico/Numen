import QtQuick
import Quickshell.Networking
import ".."

Text {
  id: root

  readonly property string state: {
    switch (Networking.connectivity) {
    case NetworkConnectivity.Full: return "online"
    case NetworkConnectivity.Limited: return "limited"
    case NetworkConnectivity.Portal: return "portal"
    case NetworkConnectivity.None: return "offline"
    default: return "…"
    }
  }

  text: root.state
  color: Config.color("foreground", "#e0e0e0")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 11)
  verticalAlignment: Text.AlignVCenter
}
