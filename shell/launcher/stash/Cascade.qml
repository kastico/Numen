import QtQuick
import Quickshell
import "../.."

// Style 7 - Cascade: a fanned stack of cards, the chosen one in front.
Item {
  id: view

  property var host: null

  readonly property int selected: view.host ? view.host.selected : 0
  readonly property int start: Math.max(0, view.selected - 2)
  readonly property var fan: view.host ? view.host.results.slice(view.start, view.start + 7) : []

  Item {
    anchors.centerIn: parent
    width: 460
    height: 400

    Repeater {
      model: view.fan

      Rectangle {
        id: slab
        required property var modelData
        required property int index

        readonly property int distance: slab.index - (view.selected - view.start)

        width: 420
        height: 56
        x: 20 + slab.distance * 8
        y: 200 + slab.distance * 46 - height / 2
        z: 10 - Math.abs(slab.distance)
        scale: 1 - Math.abs(slab.distance) * 0.04
        opacity: Math.max(0.15, 1 - Math.abs(slab.distance) * 0.22)
        radius: 10
        color: Config.color("cardBackground", "#f514191d")
        border.width: slab.distance === 0 ? 1 : 0
        border.color: Config.color("accent", "#f04a32")

        Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 160 } }

        Row {
          anchors.fill: parent
          anchors.leftMargin: 14
          anchors.rightMargin: 14
          spacing: 12

          Image {
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: 22
            source: Quickshell.iconPath(slab.modelData.icon, "application-x-executable")
            sourceSize: Qt.size(width, height)
            fillMode: Image.PreserveAspectFit
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 60
            text: slab.modelData.name
            elide: Text.ElideRight
            color: slab.distance === 0
              ? Config.color("foreground", "#e6dfd1")
              : Config.color("muted", "#8b918f")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 12
          }
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: if (view.host) {
            view.host.selected = view.start + slab.index
            view.host.launch(slab.modelData)
          }
        }
      }
    }
  }

  QueryLine {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top
    anchors.topMargin: 90
    host: view.host
    size: 14
  }
}
