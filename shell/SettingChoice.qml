import QtQuick
import "."

// Keyboard-first option row: Left/Right or Enter/Space cycles choices.
Item {
  id: root

  property string label: ""
  property string hint: ""
  property string value: ""
  property var options: []

  signal changed(var next)

  width: parent ? parent.width : 0
  height: hint !== "" ? 54 : 42
  activeFocusOnTab: true

  function indexOfValue(v) {
    for (var i = 0; i < root.options.length; i++)
      if (String(root.options[i].value) === String(v)) return i
    return -1
  }

  function cycle(dir) {
    if (!root.options || root.options.length === 0) return
    var idx = root.indexOfValue(root.value)
    if (idx < 0) idx = 0
    else idx = (idx + dir + root.options.length) % root.options.length
    root.changed(root.options[idx].value)
  }

  Rectangle {
    anchors.fill: parent
    radius: 2
    color: root.activeFocus ? Config.color("selectedFill", "#26f04a32") : (choiceHover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent")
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
    anchors.right: optionRow.left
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

  Row {
    id: optionRow
    anchors.right: parent.right
    anchors.rightMargin: 8
    anchors.verticalCenter: parent.verticalCenter
    spacing: 4

    Repeater {
      model: root.options

      Rectangle {
        id: option
        required property var modelData
        readonly property bool selected: String(option.modelData.value) === String(root.value)

        width: optionLabel.implicitWidth + (option.modelData.swatch !== undefined ? 28 : 16)
        height: 24
        radius: 2
        color: option.selected
          ? Config.color("selectedFill", "#26f04a32")
          : (optionHover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent")
        border.width: option.selected ? 1 : 0
        border.color: Config.color("accent", "#f04a32")

        Row {
          anchors.centerIn: parent
          spacing: 5

          Rectangle {
            visible: option.modelData.swatch !== undefined
            width: 8
            height: 8
            radius: 4
            anchors.verticalCenter: parent.verticalCenter
            color: option.modelData.swatch !== undefined ? option.modelData.swatch : "transparent"
          }

          Text {
            id: optionLabel
            anchors.verticalCenter: parent.verticalCenter
            text: option.modelData.label !== undefined ? option.modelData.label : String(option.modelData.value)
            color: option.selected ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 11
          }
        }

        MouseArea {
          id: optionHover
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: {
            root.forceActiveFocus()
            root.changed(option.modelData.value)
          }
        }
      }
    }
  }

  MouseArea {
    id: choiceHover
    anchors.fill: parent
    z: -1
    hoverEnabled: true
    onClicked: root.forceActiveFocus()
  }

  Keys.onLeftPressed: root.cycle(-1)
  Keys.onDownPressed: root.cycle(-1)
  Keys.onRightPressed: root.cycle(1)
  Keys.onUpPressed: root.cycle(1)
  Keys.onReturnPressed: root.cycle(1)
  Keys.onEnterPressed: root.cycle(1)
  Keys.onSpacePressed: root.cycle(1)
}
