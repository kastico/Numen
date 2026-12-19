import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import ".."

Text {
  id: root

  readonly property var sink: Pipewire.defaultAudioSink

  PwObjectTracker { objects: root.sink ? [root.sink] : [] }

  text: !root.sink ? "\uf026" : (root.sink.audio.muted ? "\uf026" : "\uf028")
  color: Config.color("foreground", "#ffffff")
  font.family: Config.value(Config.font, "family", "monospace")
  font.pixelSize: Config.value(Config.font, "size", 12)
  verticalAlignment: Text.AlignVCenter

  MouseArea {
    anchors.fill: parent
    onClicked: Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
  }
}
