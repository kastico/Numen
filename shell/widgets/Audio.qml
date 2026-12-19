import QtQuick
import Quickshell.Services.Pipewire
import ".."

Text {
  id: root

  readonly property var sink: Pipewire.defaultAudioSink

  PwObjectTracker { objects: root.sink ? [root.sink] : [] }

  text: !root.sink ? "" : (root.sink.audio.muted ? "muted" : Math.round(root.sink.audio.volume * 100) + "%")
  color: Config.color("foreground", "#e0e0e0")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 11)
  verticalAlignment: Text.AlignVCenter
}
