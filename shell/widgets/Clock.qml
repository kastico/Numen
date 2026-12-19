import QtQuick
import Quickshell
import ".."

Text {
  id: root

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  text: Qt.formatDateTime(clock.date, Config.value(Config.tokens.clock, "format", "ddd HH:mm"))
  color: Config.color("foreground", "#e0e0e0")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 11)
  verticalAlignment: Text.AlignVCenter
}
