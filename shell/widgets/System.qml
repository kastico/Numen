import QtQuick
import Quickshell
import Quickshell.Io
import ".."

BarButton {
  id: root

  property var stats: ({ cpu: 0, ram: { percent: 0, usedMb: 0, totalMb: 0 }, gpu: { percent: null } })

  function pct(value) {
    return Math.round(value || 0) + "%"
  }

  readonly property string gpuText: root.stats.gpu && root.stats.gpu.percent !== null
    ? "  GPU " + root.pct(root.stats.gpu.percent)
    : ""

  glyph: "CPU " + root.pct(root.stats.cpu)
    + "  RAM " + root.pct(root.stats.ram ? root.stats.ram.percent : 0)
    + root.gpuText

  active: root.ui && root.ui.popup === "system"
  onClicked: root.togglePopup("system")

  Process {
    id: poll
    command: [Config.platformDir + "/system-stats"]
    stdout: StdioCollector {
      onStreamFinished: {
        try { root.stats = JSON.parse(text) } catch (e) {}
      }
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!poll.running) poll.running = true
  }
}
