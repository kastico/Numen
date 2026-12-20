import QtQuick
import "."

// Keyboard-first action/link row: Enter/Space or click runs it.
Item {
  id: root

  property string label: ""
  property string hint: ""
  property string value: ""

  signal triggered()

  width: parent ? parent.width : 0
  height: hint !== "" ? 54 : 42
  activeFocusOnTab: true

  Rectangle {
    anchors.fill: parent
    radius: 2
    color: root.activeFocus ? Config.color("selectedFill", "#26f04a32") : (actionHover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent")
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
    anchors.right: actionValue.left
    anchors.rightMargin: 10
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

  Text {
    id: actionValue
    anchors.right: arrow.left
    anchors.rightMargin: 8
    anchors.verticalCenter: parent.verticalCenter
    width: Math.min(implicitWidth, 180)
    horizontalAlignment: Text.AlignRight
    elide: Text.ElideRight
    visible: root.value !== ""
    text: root.value
    color: Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 11
  }

  Text {
    id: arrow
    anchors.right: parent.right
    anchors.rightMargin: 10
    anchors.verticalCenter: parent.verticalCenter
    text: "›"
    color: Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 15
  }

  MouseArea {
    id: actionHover
    anchors.fill: parent
    z: -1
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      root.forceActiveFocus()
      root.triggered()
    }
  }

  Keys.onReturnPressed: root.triggered()
  Keys.onEnterPressed: root.triggered()
  Keys.onSpacePressed: root.triggered()
}
