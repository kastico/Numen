import QtQuick
import Quickshell
import "../.."

// Style 5 - Ledger: a dense, numbered list with hairlines, like an index page.
Item {
  id: view

  property var host: null
  readonly property var runes: ["Ⅰ", "Ⅱ", "Ⅲ", "Ⅳ", "Ⅴ", "Ⅵ", "Ⅶ", "Ⅷ", "Ⅸ", "Ⅹ", "Ⅺ", "Ⅻ"]

  PopupCard {
    id: card
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top
    anchors.topMargin: 110
    width: 440
    height: content.implicitHeight + card.contentPadding * 2

    Column {
      id: content
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.margins: card.contentPadding
      spacing: 10

      Item {
        width: parent.width
        height: 24

        Text {
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          text: "☰ LEDGER"
          color: Config.color("accent", "#f04a32")
          font.family: Config.value(Config.font, "display", "DejaVu Serif")
          font.pixelSize: 15
          font.letterSpacing: 3
        }

        Text {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          text: (view.host ? view.host.count : 0) + " entries"
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 9
        }
      }

      QueryLine {
        host: view.host
        size: 12
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
      }

      Column {
        width: parent.width

        Repeater {
          model: view.host ? view.host.results.slice(0, 12) : []

          Item {
            id: row
            required property var modelData
            required property int index

            readonly property bool picked: view.host ? row.index === view.host.selected : false

            width: parent.width
            height: 34

            Rectangle {
              anchors.fill: parent
              color: row.picked ? Config.color("selectedFill", "#26f04a32") : "transparent"
            }

            Rectangle {
              anchors.left: parent.left
              anchors.verticalCenter: parent.verticalCenter
              width: 2
              height: parent.height - 10
              color: Config.color("accent", "#f04a32")
              visible: row.picked
            }

            Text {
              anchors.left: parent.left
              anchors.leftMargin: 8
              anchors.verticalCenter: parent.verticalCenter
              width: 16
              text: view.runes[row.index % view.runes.length]
              color: row.picked ? Config.color("accent", "#f04a32") : Config.color("muted", "#8b918f")
              font.family: Config.value(Config.font, "display", "DejaVu Serif")
              font.pixelSize: 11
            }

            Image {
              anchors.left: parent.left
              anchors.leftMargin: 30
              anchors.verticalCenter: parent.verticalCenter
              width: 16
              height: 16
              source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
              sourceSize: Qt.size(width, height)
              fillMode: Image.PreserveAspectFit
            }

            Text {
              anchors.left: parent.left
              anchors.leftMargin: 54
              anchors.right: parent.right
              anchors.rightMargin: 18
              anchors.verticalCenter: parent.verticalCenter
              text: row.modelData.name
              color: row.picked ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f")
              elide: Text.ElideRight
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 11
            }

            Text {
              anchors.right: parent.right
              anchors.rightMargin: 6
              anchors.verticalCenter: parent.verticalCenter
              text: "›"
              color: Config.color("muted", "#8b918f")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 12
            }

            Rectangle {
              anchors.bottom: parent.bottom
              width: parent.width
              height: 1
              color: Config.color("border", "#2a3035")
              opacity: 0.4
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: if (view.host) {
                view.host.selected = row.index
                view.host.launch(row.modelData)
              }
            }
          }
        }
      }

      Text {
        text: "↑↓ move · enter cast · esc banish"
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 9
      }
    }
  }
}
