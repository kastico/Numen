import QtQuick
import ".."

// Style 5 - Ticker: a thin strip at the top edge. The chosen entry is named in
// the middle, the whole result set is one row of pips underneath.
Item {
  id: view

  property var host: null

  function pipColor(kind) {
    if (kind === "action") return Qt.rgba(0.94, 0.29, 0.2, 0.55)
    if (kind === "widget") return Qt.rgba(0.34, 0.72, 0.65, 0.55)
    return Config.color("muted", "#8b918f")
  }

  PopupCard {
    id: card
    anchors.top: parent.top
    anchors.topMargin: 36
    anchors.horizontalCenter: parent.horizontalCenter
    width: 780
    height: content.implicitHeight + card.contentPadding * 2

    Column {
      id: content
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.margins: card.contentPadding
      spacing: 8

      Item {
        width: parent.width
        height: 26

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
            size: 12
          }
        }

        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.verticalCenter: parent.verticalCenter
          text: view.host && view.host.current ? view.host.current.name : "…"
          color: Config.color("foreground", "#e6dfd1")
          font.family: Config.value(Config.font, "display", "DejaVu Serif")
          font.pixelSize: 18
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

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
        opacity: 0.6
      }

      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 2
        height: 14

        Repeater {
          model: view.host ? view.host.results.slice(0, 48) : []

          Rectangle {
            required property var modelData
            required property int index

            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: view.host && index === view.host.selected ? 14 : 7
            radius: 1
            color: view.host && index === view.host.selected
              ? Config.color("accent", "#f04a32")
              : view.pipColor(modelData.kind)
            Behavior on height { NumberAnimation { duration: 120 } }
          }
        }
      }
    }
  }
}
