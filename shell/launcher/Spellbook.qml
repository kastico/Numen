import QtQuick
import Quickshell
import ".."

// Style 3 - Spellbook: everything grouped by kind in one page, apps first,
// then commands, then widgets, each under its own heading.
Item {
  id: view

  property var host: null

  readonly property var sections: [
    { kind: "app", label: "Apps" },
    { kind: "action", label: "Commands" },
    { kind: "widget", label: "Widgets" }
  ]

  function itemsOf(kind) {
    if (!view.host) return []
    return view.host.results.filter(function(entry) { return entry.kind === kind }).slice(0, 4)
  }

  PopupCard {
    id: card
    anchors.centerIn: parent
    width: 640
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
        height: 26

        Text {
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          text: "❖ SPELLBOOK"
          color: Config.color("accent", "#f04a32")
          font.family: Config.value(Config.font, "display", "DejaVu Serif")
          font.pixelSize: 17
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
        size: 13
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
      }

      Column {
        width: parent.width
        spacing: 8

        Repeater {
          model: view.sections

          Column {
            id: section
            required property var modelData
            readonly property var items: view.itemsOf(section.modelData.kind)

            width: parent.width
            spacing: 1
            visible: section.items.length > 0

            Item {
              width: parent.width
              height: 20

              Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: section.modelData.label.toUpperCase()
                color: Config.color("accent", "#f04a32")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 8
                font.letterSpacing: 2
              }
            }

            Repeater {
              model: section.items

              Item {
                id: row
                required property var modelData
                readonly property bool picked: view.host ? row.modelData === view.host.current : false

                width: section.width
                height: 30

                Rectangle {
                  anchors.fill: parent
                  color: row.picked ? Config.color("selectedFill", "#26f04a32") : "transparent"
                }

                Rectangle {
                  anchors.left: parent.left
                  anchors.verticalCenter: parent.verticalCenter
                  width: 2
                  height: parent.height - 10
                  visible: row.picked
                  color: Config.color("accent", "#f04a32")
                }

                Text {
                  anchors.left: parent.left
                  anchors.leftMargin: 8
                  anchors.verticalCenter: parent.verticalCenter
                  width: 18
                  text: row.modelData.glyph || "◆"
                  color: row.picked ? Config.color("accent", "#f04a32") : Config.color("muted", "#8b918f")
                  font.family: Config.value(Config.font, "family", "monospace")
                  font.pixelSize: 11
                }

                Text {
                  anchors.left: parent.left
                  anchors.leftMargin: 30
                  anchors.right: parent.right
                  anchors.rightMargin: 8
                  anchors.verticalCenter: parent.verticalCenter
                  text: row.modelData.name
                  elide: Text.ElideRight
                  color: row.picked ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f")
                  font.family: Config.value(Config.font, "family", "monospace")
                  font.pixelSize: 11
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: if (view.host) {
                    view.host.selected = view.host.results.indexOf(row.modelData)
                    view.host.launch(row.modelData)
                  }
                }
              }
            }
          }
        }

        Text {
          visible: view.host && view.host.count === 0
          width: parent.width
          height: 60
          verticalAlignment: Text.AlignVCenter
          horizontalAlignment: Text.AlignHCenter
          text: "the book is blank"
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "display", "DejaVu Serif")
          font.pixelSize: 13
          font.italic: true
        }
      }
    }
  }
}
