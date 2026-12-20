import QtQuick
import "."

// The typed query with a breathing cursor. Shared by every launcher style so
// they all read the same text from the host.
Row {
  id: root

  property var host: null
  property int size: 13
  property string placeholder: "speak a name…"

  spacing: 3

  Text {
    anchors.verticalCenter: parent.verticalCenter
    text: root.host && root.host.query !== "" ? root.host.query : root.placeholder
    color: root.host && root.host.query !== ""
      ? Config.color("foreground", "#e6dfd1")
      : Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: root.size
  }

  Rectangle {
    anchors.verticalCenter: parent.verticalCenter
    width: 7
    height: 2
    color: Config.color("accent", "#f04a32")

    SequentialAnimation on opacity {
      loops: Animation.Infinite
      NumberAnimation { from: 1; to: 0; duration: 520; easing.type: Easing.InOutSine }
      NumberAnimation { from: 0; to: 1; duration: 520; easing.type: Easing.InOutSine }
    }
  }
}
