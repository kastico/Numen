import QtQuick
import Quickshell
import "."

// One entry in a launcher style: icon (or kind glyph) over a small name,
// highlighted when picked. Clicking runs it through the host, same as Enter.
Item {
  id: root

  property var entry: null
  property var host: null
  property bool picked: false
  property bool showName: true
  property int iconSize: 28

  implicitWidth: root.showName ? 78 : root.iconSize + 16
  implicitHeight: showName ? 66 : iconSize + 16

  readonly property bool hasIcon: root.entry !== null && root.entry !== undefined && String(root.entry.icon || "") !== ""

  Behavior on iconSize { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

  Rectangle {
    anchors.fill: parent
    radius: 8
    color: root.picked ? Config.color("selectedFill", "#26f04a32") : "transparent"
    border.width: root.picked ? 1 : 0
    border.color: Config.color("accent", "#f04a32")
    Behavior on color { ColorAnimation { duration: 140 } }
  }

  Image {
    id: icon
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: root.showName ? -7 : 0
    width: root.iconSize
    height: root.iconSize
    visible: root.hasIcon
    source: root.hasIcon ? Quickshell.iconPath(root.entry.icon, "application-x-executable") : ""
    sourceSize: Qt.size(width, height)
    fillMode: Image.PreserveAspectFit
  }

  Text {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: root.showName ? -7 : 0
    visible: !root.hasIcon
    text: root.entry ? String(root.entry.glyph || "✦") : ""
    color: root.picked ? Config.color("accent", "#f04a32") : Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: Math.max(10, Math.round(root.iconSize * 0.6))
  }

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 5
    width: parent.width - 8
    visible: root.showName
    text: root.entry ? root.entry.name : ""
    color: root.picked ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f")
    elide: Text.ElideRight
    horizontalAlignment: Text.AlignHCenter
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 9
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: if (root.host && root.entry) root.host.launch(root.entry)
  }
}
