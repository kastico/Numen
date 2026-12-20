import QtQuick
import "../.."

// Style 1 - Grimoire: a wide page of app sigils in a flowing grid.
Item {
  id: view

  property var host: null

  PopupCard {
    id: card
    anchors.centerIn: parent
    width: 700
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
        height: 28

        Text {
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          text: "✦ GRIMOIRE"
          color: Config.color("accent", "#f04a32")
          font.family: Config.value(Config.font, "display", "DejaVu Serif")
          font.pixelSize: 17
          font.letterSpacing: 3
        }

        Text {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          text: (view.host ? view.host.count : 0) + " sigils"
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 10
        }
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
      }

      Row {
        spacing: 8

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "❖"
          color: Config.color("accent", "#f04a32")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 12
        }

        QueryLine {
          anchors.verticalCenter: parent.verticalCenter
          host: view.host
          size: 13
        }
      }

      Flow {
        width: parent.width
        spacing: 6

        Repeater {
          model: view.host ? view.host.results.slice(0, 30) : []

          AppTile {
            app: modelData
            host: view.host
            picked: view.host ? index === view.host.selected : false
          }
        }
      }

      Text {
        visible: view.host && view.host.count === 0
        width: parent.width
        height: visible ? 70 : 0
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        text: "no sigil answers to that name"
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 13
        font.italic: true
      }

      Text {
        text: "↑↓←→ move · enter cast · esc banish"
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 9
      }
    }
  }
}
