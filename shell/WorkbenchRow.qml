import QtQuick
import Quickshell
import "."

// One Workbench row: glyph or app icon, label, hint, right-aligned value and a
// chevron for entries that open something. Shared by every menu layout.
Rectangle {
  id: root

  property var host: null
  property var entry: null
  property string entryId: ""
  property int rowIndex: 0
  property bool selected: false

  readonly property bool isGroup: entry !== null && entry !== undefined && entry.group === true
  readonly property bool hasSubmenu: entry && (entry.group || entry.action && entry.action.view !== undefined || entry.category !== undefined)
  readonly property bool hasValue: entry && entry.value !== undefined && entry.value !== ""
  readonly property int valueWidth: entry && entry.valueWidth !== undefined ? entry.valueWidth : 112

  width: parent ? parent.width : 0
  height: root.isGroup ? 30 : (root.host ? root.host.rowHeight : 42)
  radius: 2
  color: hover.containsMouse
    ? (root.selected ? Config.color("selectedFill", "#26f04a32") : Config.color("hoverFill", "#14e6dfd1"))
    : (root.selected ? Config.color("selectedFill", "#26f04a32") : "transparent")

  Rectangle {
    visible: root.selected
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    width: 2
    height: parent.height - 10
    color: Config.color("accent", "#f04a32")
  }

  Image {
    visible: root.entry && root.entry.image !== undefined
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: parent.left
    anchors.leftMargin: 8
    width: 18
    height: 18
    source: root.entry && root.entry.image ? root.entry.image : ""
    sourceSize: Qt.size(width, height)
    fillMode: Image.PreserveAspectFit
  }

  Text {
    visible: !(root.entry && root.entry.image !== undefined)
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: parent.left
    anchors.leftMargin: 8
    width: 18
    horizontalAlignment: Text.AlignHCenter
    text: root.entry ? (root.entry.icon || "") : ""
    color: root.selected ? Config.color("accent", "#f04a32") : Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 15
  }

  Column {
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: parent.left
    anchors.leftMargin: 36
    anchors.right: parent.right
    anchors.rightMargin: 8 + (root.hasValue ? root.valueWidth + 6 : 0) + (root.hasSubmenu ? 18 : 0)
    spacing: 1

    Text {
      width: parent.width
      elide: Text.ElideRight
      text: root.entry ? (root.entry.label || "") : ""
      color: root.entry && (root.entry.group || root.entry.selected)
        ? Config.color("accent", "#f04a32")
        : Config.color("foreground", "#e6dfd1")
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: root.isGroup ? 11 : 14
      font.bold: root.isGroup
    }

    Text {
      width: parent.width
      visible: root.entry && root.entry.hint !== undefined && root.entry.hint !== ""
      elide: Text.ElideRight
      text: root.entry && root.entry.hint ? root.entry.hint : ""
      color: Config.color("muted", "#8b918f")
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: 10
    }
  }

  Text {
    visible: root.hasValue
    anchors.verticalCenter: parent.verticalCenter
    anchors.right: parent.right
    anchors.rightMargin: 8 + (root.hasSubmenu ? 18 : 0)
    width: Math.min(implicitWidth, root.valueWidth)
    horizontalAlignment: Text.AlignRight
    elide: Text.ElideRight
    text: root.hasValue ? String(root.entry.value) : ""
    color: Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 11
  }

  Text {
    anchors.verticalCenter: parent.verticalCenter
    anchors.right: parent.right
    anchors.rightMargin: 8
    visible: root.hasSubmenu
    text: "›"
    color: Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 16
  }

  MouseArea {
    id: hover
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      if (!root.host) return
      root.host.selected = root.rowIndex
      root.host.activate(root.entryId)
    }
  }
}
