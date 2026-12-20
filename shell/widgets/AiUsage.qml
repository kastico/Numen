import QtQuick
import Quickshell
import Quickshell.Io
import ".."

BarButton {
  id: root

  property var providers: []
  readonly property var first: root.providers.length > 0 ? root.providers[0] : null
  readonly property bool hasPercent: root.first && root.first.percent !== null && root.first.percent !== undefined

  glyph: "󰚩" + (root.hasPercent
    ? " " + Math.round(root.first.percent) + "%" + (root.providers.length > 1 ? " +" + (root.providers.length - 1) : "")
    : "")
  active: root.ui && root.ui.popup === "ai"
  textColor: root.first ? Config.color("foreground", "#ffffff") : Config.color("muted", "#9a9a9a")
  onClicked: root.togglePopup("ai")

  Process {
    id: poll
    command: [Config.platformDir + "/ai-usage"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          var data = JSON.parse(text)
          root.providers = data && data.providers ? data.providers : []
        } catch (e) {
          root.providers = []
        }
      }
    }
  }

  Timer {
    interval: 60000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!poll.running) poll.running = true
  }
}
