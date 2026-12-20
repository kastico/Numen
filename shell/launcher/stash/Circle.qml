import QtQuick
import Quickshell
import "../.."

// Style 4 - Circle: the eight nearest answers on a ring around the chosen one.
Item {
  id: view

  property var host: null
  readonly property var ring: view.host ? view.host.results.slice(0, 8) : []
  readonly property int radius: 150
  readonly property int hub: 420

  Item {
    anchors.centerIn: parent
    width: view.hub
    height: view.hub

    Repeater {
      model: view.ring

      Item {
        id: node
        required property var modelData
        required property int index

        readonly property real angle: -Math.PI / 2 + node.index * (2 * Math.PI / Math.max(1, view.ring.length))
        readonly property bool picked: view.host
          ? node.index === (view.host.selected % Math.max(1, view.ring.length))
          : false

        width: 56
        height: 56
        x: view.hub / 2 + Math.cos(node.angle) * view.radius - width / 2
        y: view.hub / 2 + Math.sin(node.angle) * view.radius - height / 2
        scale: node.picked ? 1.2 : 0.9
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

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
          width: 30
          height: 30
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

    Column {
      anchors.centerIn: parent
      width: 160
      spacing: 6

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: "✧"
        color: Config.color("accent", "#f04a32")
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 20
      }

      Text {
        width: parent.width
        text: view.host && view.host.current ? view.host.current.name : "…"
        color: Config.color("foreground", "#e6dfd1")
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 15
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: "enter to cast"
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 9
      }
    }
  }

  QueryLine {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 70
    host: view.host
    size: 14
  }
}
