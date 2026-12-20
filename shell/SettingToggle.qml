import QtQuick
import "."

// Keyboard-first switch row: Space/Enter or Left/Right toggles.
Item {
  id: root

  property string label: ""
  property string hint: ""
  property bool checked: false

  signal toggled()

  width: parent ? parent.width : 0
  height: hint !== "" ? 54 : 42
  activeFocusOnTab: true

  Rectangle {
    anchors.fill: parent
    radius: 2
    color: root.activeFocus ? Config.color("selectedFill", "#26f04a32") : (toggleHover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent")
    border.width: root.activeFocus ? 1 : 0
    border.color: Config.color("accent", "#f04a32")

    Rectangle {
      visible: root.activeFocus
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      width: 2
      height: parent.height - 12
      color: Config.color("accent", "#f04a32")
    }
  }

  Column {
    anchors.left: parent.left
    anchors.leftMargin: 12
    anchors.verticalCenter: parent.verticalCenter
    anchors.right: toggle.left
    anchors.rightMargin: 12
    spacing: 1

    Text {
      width: parent.width
      text: root.label
      elide: Text.ElideRight
      color: Config.color("foreground", "#e6dfd1")
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: 13
    }

    Text {
      visible: root.hint !== ""
      width: parent.width
      text: root.hint
      elide: Text.ElideRight
      color: Config.color("muted", "#8b918f")
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: 10
    }
  }

  Rectangle {
    id: toggle
    anchors.right: parent.right
    anchors.rightMargin: 10
    anchors.verticalCenter: parent.verticalCenter
    width: 32
    height: 18
    radius: 9
    color: root.checked ? Config.color("accent", "#f04a32") : Config.color("border", "#2a3035")

    Rectangle {
      width: 12
      height: 12
      radius: 6
      anchors.verticalCenter: parent.verticalCenter
      x: root.checked ? parent.width - width - 3 : 3
      color: Config.color("foreground", "#e6dfd1")
    }
  }

  MouseArea {
    id: toggleHover
    anchors.fill: parent
    z: -1
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      root.forceActiveFocus()
      root.toggled()
    }
  }

  Keys.onSpacePressed: root.toggled()
  Keys.onReturnPressed: root.toggled()
  Keys.onEnterPressed: root.toggled()
  Keys.onLeftPressed: root.toggled()
  Keys.onRightPressed: root.toggled()
}
