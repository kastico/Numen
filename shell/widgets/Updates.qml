import QtQuick
import Quickshell
import Quickshell.Io
import ".."

Text {
  id: root

  property var info: ({})

  Process {
    id: check
    command: [Config.platformDir + "/update-check"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          root.info = JSON.parse(text)
        } catch (e) {
          root.info = ({})
        }
      }
    }
  }

  Timer {
    interval: 30 * 60 * 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: check.running = true
  }

  text: root.info.count > 0 ? root.info.count + " updates" : ""
  color: Config.color("foreground", "#e0e0e0")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 11)
  verticalAlignment: Text.AlignVCenter

  MouseArea {
    anchors.fill: parent
    onClicked: Quickshell.execDetached(Config.terminal.concat([Config.platformDir + "/update-apply"]))
  }
}
