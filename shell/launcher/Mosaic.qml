import QtQuick
import Quickshell
import ".."

// Style 10 - Mosaic: one big chosen tile on the left, the rest as a tight
// mosaic of small sigils on the right.
Item {
  id: view

  property var host: null
  readonly property var current: view.host ? view.host.current : null
  readonly property var others: view.host
    ? view.host.results.filter(function(app, index) { return index !== view.host.selected })
    : []

  PopupCard {
    id: card
    anchors.centerIn: parent
    width: 660
    height: content.implicitHeight + card.contentPadding * 2

    Column {
      id: content
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.margins: card.contentPadding
      spacing: 12

      Item {
        width: parent.width
        height: 24

        Text {
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          text: "◈ MOSAIC"
          color: Config.color("accent", "#f04a32")
          font.family: Config.value(Config.font, "display", "DejaVu Serif")
          font.pixelSize: 16
          font.letterSpacing: 3
        }

        Text {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          text: (view.host ? view.host.count : 0) + " shards"
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 9
        }
      }

      QueryLine {
        host: view.host
        size: 13
      }

      Row {
        width: parent.width
        spacing: 14

        Column {
          width: 180
          spacing: 8

          Rectangle {
            width: parent.width
            height: 120
            radius: 14
            color: Config.color("islandSurface", "#12e6dfd1")
            border.width: 1
            border.color: Config.color("accent", "#f04a32")

            Image {
              anchors.centerIn: parent
              width: 72
              height: 72
              source: view.current ? Quickshell.iconPath(view.current.icon, "application-x-executable") : ""
              sourceSize: Qt.size(width, height)
              fillMode: Image.PreserveAspectFit
            }
          }

          Text {
            width: parent.width
            text: view.current ? view.current.name : "…"
            color: Config.color("foreground", "#e6dfd1")
            elide: Text.ElideRight
            font.family: Config.value(Config.font, "display", "DejaVu Serif")
            font.pixelSize: 15
          }

          Text {
            width: parent.width
            text: view.current && view.current.command ? view.current.command.join(" ") : ""
            color: Config.color("muted", "#8b918f")
            elide: Text.ElideRight
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 9
          }
        }

        Flow {
          width: parent.width - 194
          spacing: 6

          Repeater {
            model: view.others.slice(0, 24)

            Rectangle {
              required property var modelData

              width: 44
              height: 44
              radius: 10
              color: Config.color("islandTile", "#0de6dfd1")

              Image {
                anchors.centerIn: parent
                width: 24
                height: 24
                source: Quickshell.iconPath(parent.modelData.icon, "application-x-executable")
                sourceSize: Qt.size(width, height)
                fillMode: Image.PreserveAspectFit
              }

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: if (view.host) view.host.launch(parent.modelData)
              }
            }
          }
        }
      }
    }
  }
}
