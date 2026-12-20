import QtQuick
import ".."

// Style 2 - Invocation: a strip at the bottom edge, tiles over the spoken word.
Item {
  id: view

  property var host: null

  PopupCard {
    id: card
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 48
    width: 620
    height: content.implicitHeight + card.contentPadding * 2

    Column {
      id: content
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.margins: card.contentPadding
      spacing: 12

      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8

        Repeater {
          model: view.host ? view.host.results.slice(0, 6) : []

          AppTile {
            app: modelData
            host: view.host
            picked: view.host ? index === view.host.selected : false
            iconSize: picked ? 40 : 24
          }
        }
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
      }

      Item {
        width: parent.width
        height: 20

        Row {
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          spacing: 6

          Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "❯"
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

        Text {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          text: (view.host ? view.host.count : 0) + " answers"
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 9
        }
      }
    }
  }
}
