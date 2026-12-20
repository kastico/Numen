import QtQuick
import "."

// The search field's look. The real TextInput lives in the Workbench host,
// which owns every keystroke; this only draws the query and the cursor.
Rectangle {
  id: root

  property var host: null
  property string placeholder: "Search " + (root.host ? root.host.pageTitle.toLowerCase() : "") + "…"

  implicitHeight: 34
  radius: 2
  color: Config.color("surface", "#171d21")
  border.width: 1
  border.color: Config.color("border", "#2a3035")

  Text {
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: parent.left
    anchors.leftMargin: 10
    text: "󰍉"
    color: Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 13
  }

  Row {
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: parent.left
    anchors.leftMargin: 34
    spacing: 2

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.host && root.host.query !== "" ? root.host.query : root.placeholder
      color: root.host && root.host.query !== ""
        ? Config.color("foreground", "#e6dfd1")
        : Config.color("muted", "#8b918f")
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: 13
    }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: 1
      height: 14
      color: Config.color("accent", "#f04a32")

      SequentialAnimation on opacity {
        loops: Animation.Infinite
        NumberAnimation { from: 1; to: 0; duration: 520; easing.type: Easing.InOutSine }
        NumberAnimation { from: 0; to: 1; duration: 520; easing.type: Easing.InOutSine }
      }
    }
  }
}
