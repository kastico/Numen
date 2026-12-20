import QtQuick
import Quickshell
import "../.."

// Style 9 - Dial: the answers sit on a half circle like a gauge, the chosen
// one lit at the top of the sweep.
Item {
  id: view

  property var host: null
  readonly property var ring: view.host ? view.host.results.slice(0, 9) : []
  readonly property int radius: 250

  Item {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    width: view.radius * 2
    height: view.radius

    Repeater {
      model: view.ring

      Item {
        id: node
        required property var modelData
        required property int index

        readonly property real angle: Math.PI + (node.index + 0.5) * Math.PI / Math.max(1, view.ring.length)
        readonly property bool picked: view.host
          ? node.index === (view.host.selected % Math.max(1, view.ring.length))
          : false

        width: 44
        height: 44
        x: view.radius + Math.cos(node.angle) * view.radius - width / 2
        y: view.radius + Math.sin(node.angle) * view.radius - height / 2
        scale: node.picked ? 1.3 : 0.85
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

        Rectangle {
          anchors.fill: parent
          radius: width / 2
          color: Config.color("islandSurface", "#12e6dfd1")
          border.width: 1
          border.color: node.picked
            ? Config.color("accent", "#f04a32")
            : Config.color("islandHairline", "#26f04a32")
        }

        Image {
          anchors.centerIn: parent
          width: 24
          height: 24
          source: Quickshell.iconPath(node.modelData.icon, "application-x-executable")
          sourceSize: Qt.size(width, height)
          fillMode: Image.PreserveAspectFit
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: if (view.host) {
            view.host.selected = node.index
            view.host.launch(node.modelData)
          }
        }
      }
    }
  }

  Column {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: -20
    spacing: 8

    QueryLine {
      anchors.horizontalCenter: parent.horizontalCenter
      host: view.host
      size: 18
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: view.host && view.host.current ? view.host.current.name : "…"
      color: Config.color("muted", "#8b918f")
      font.family: Config.value(Config.font, "display", "DejaVu Serif")
      font.pixelSize: 13
    }
  }
}
