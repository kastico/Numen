import QtQuick
import Quickshell
import "."

// One app in a launcher style: icon over a small name, highlighted when picked.
// Clicking launches through the host, same as Enter.
Item {
  id: root

  property var app: null
  property var host: null
  property bool picked: false
  property int iconSize: 28

  implicitWidth: 78
  implicitHeight: 66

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
    anchors.verticalCenterOffset: -7
    width: root.iconSize
    height: root.iconSize
    source: root.app ? Quickshell.iconPath(root.app.icon, "application-x-executable") : ""
    sourceSize: Qt.size(width, height)
    fillMode: Image.PreserveAspectFit
  }

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 5
    width: parent.width - 8
    text: root.app ? root.app.name : ""
    color: root.picked ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f")
    elide: Text.ElideRight
    horizontalAlignment: Text.AlignHCenter
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 9
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: if (root.host && root.app) root.host.launch(root.app)
  }
}
