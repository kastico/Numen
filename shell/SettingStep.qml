import QtQuick
import "."

// Keyboard-first numeric setting row: focus, Left/Right or Up/Down to adjust.
Item {
  id: root

  property string label: ""
  property string hint: ""
  property real value: 0
  property real min: 0
  property real max: 100
  property real step: 1
  property string suffix: ""

  signal changed(real next)

  width: parent ? parent.width : 0
  height: hint !== "" ? 54 : 42
  activeFocusOnTab: true

  function adjust(delta) {
    var next = Math.max(root.min, Math.min(root.max, root.value + delta))
    if (next !== root.value) root.changed(next)
  }

  Rectangle {
    anchors.fill: parent
    radius: 2
    color: root.activeFocus ? Config.color("selectedFill", "#26f04a32") : (stepHover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent")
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
    anchors.right: controls.left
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

  Row {
    id: controls
    anchors.right: parent.right
    anchors.rightMargin: 8
    anchors.verticalCenter: parent.verticalCenter
    spacing: 4

    Rectangle {
      width: 24
      height: 24
      radius: 2
      color: minusHover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent"

      Text {
        anchors.centerIn: parent
        text: "‹"
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 16
      }

      MouseArea {
        id: minusHover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: { root.forceActiveFocus(); root.adjust(-root.step) }
      }
    }

    Text {
      width: 76
      horizontalAlignment: Text.AlignHCenter
      anchors.verticalCenter: parent.verticalCenter
      text: root.value + root.suffix
      color: Config.color("foreground", "#e6dfd1")
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: 12
    }

    Rectangle {
      width: 24
      height: 24
      radius: 2
      color: plusHover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent"

      Text {
        anchors.centerIn: parent
        text: "›"
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 16
      }

      MouseArea {
        id: plusHover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: { root.forceActiveFocus(); root.adjust(root.step) }
      }
    }
  }

  MouseArea {
    id: stepHover
    anchors.fill: parent
    z: -1
    hoverEnabled: true
    onClicked: root.forceActiveFocus()
  }

  Keys.onLeftPressed: root.adjust(-root.step)
  Keys.onDownPressed: root.adjust(-root.step)
  Keys.onRightPressed: root.adjust(root.step)
  Keys.onUpPressed: root.adjust(root.step)
}
