import QtQuick
import ".."

// Style 4 - Tape: a narrow receipt on the left, every entry on one line, the
// chosen one held in the middle as the list scrolls under it.
Item {
  id: view

  property var host: null

  readonly property int line: 28
  readonly property int visibleLines: 11
  readonly property int selected: view.host ? view.host.selected : 0
  readonly property int middle: Math.floor(view.visibleLines / 2)

  PopupCard {
    id: card
    anchors.left: parent.left
    anchors.leftMargin: 40
    anchors.verticalCenter: parent.verticalCenter
    width: 340
    height: content.implicitHeight + card.contentPadding * 2

    Column {
      id: content
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.margins: card.contentPadding
      spacing: 8

      QueryLine {
        host: view.host
        size: 12
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
      }

      Item {
        width: parent.width
        height: view.line * view.visibleLines
        clip: true

        Column {
          width: parent.width
          y: parent.height / 2 - view.middle * view.line - view.line / 2
          Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

          Repeater {
            model: view.host ? view.host.results.slice(0, 40) : []

            Item {
              id: row
              required property var modelData
              required property int index

              readonly property int distance: row.index - view.selected
              readonly property bool picked: row.distance === 0

              width: parent.width
              height: view.line
              opacity: Math.max(0.12, 1 - Math.abs(row.distance) * 0.2)

              Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 18
                text: row.picked ? "▸" : ""
                color: Config.color("accent", "#f04a32")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 11
              }

              Text {
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                width: 14
                text: row.modelData.glyph || (row.modelData.kind === "app" ? "◆" : "")
                color: Config.color("muted", "#8b918f")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 10
              }

              Text {
                anchors.left: parent.left
                anchors.leftMargin: 40
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.name
                elide: Text.ElideRight
                color: row.picked ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 11
                font.bold: row.picked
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
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
      }

      Text {
        text: (view.host ? view.host.count : 0) + " entries · ⏎ cast"
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 9
      }
    }
  }
}
