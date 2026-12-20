import QtQuick
import Quickshell
import "../.."

// Style 6 - Codex: an open book. The list on the left leaf, the chosen app
// spelled out on the right leaf.
Item {
  id: view

  property var host: null
  readonly property var current: view.host ? view.host.current : null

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
        height: 26

        Text {
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          text: "❦ CODEX"
          color: Config.color("accent", "#f04a32")
          font.family: Config.value(Config.font, "display", "DejaVu Serif")
          font.pixelSize: 17
          font.letterSpacing: 3
        }

        Text {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          text: (view.host ? view.host.count : 0) + " leaves"
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 10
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

      Row {
        width: parent.width
        spacing: 18

        Column {
          width: (parent.width - 18) * 0.58
          spacing: 1

          Repeater {
            model: view.host ? view.host.results.slice(0, 9) : []

            Item {
              id: leaf
              required property var modelData
              required property int index

              readonly property bool picked: view.host ? leaf.index === view.host.selected : false

              width: parent.width
              height: 27

              Rectangle {
                anchors.fill: parent
                color: leaf.picked ? Config.color("selectedFill", "#26f04a32") : "transparent"
              }

              Text {
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                text: ("0" + (leaf.index + 1)).slice(-2)
                color: leaf.picked ? Config.color("accent", "#f04a32") : Config.color("muted", "#8b918f")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 9
              }

              Text {
                anchors.left: parent.left
                anchors.leftMargin: 32
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: leaf.modelData.name
                elide: Text.ElideRight
                color: leaf.picked ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 11
              }

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: if (view.host) {
                  view.host.selected = leaf.index
                  view.host.launch(leaf.modelData)
                }
              }
            }
          }
        }

        Rectangle {
          width: 1
          height: parent.height
          color: Config.color("border", "#2a3035")
        }

        Column {
          width: (parent.width - 18) * 0.36
          spacing: 8

          Item {
            width: parent.width
            height: 64

            Image {
              anchors.centerIn: parent
              width: 56
              height: 56
              source: view.current ? Quickshell.iconPath(view.current.icon, "application-x-executable") : ""
              sourceSize: Qt.size(width, height)
              fillMode: Image.PreserveAspectFit
            }
          }

          Text {
            width: parent.width
            text: view.current ? view.current.name : "…"
            color: Config.color("foreground", "#e6dfd1")
            wrapMode: Text.WordWrap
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

          Text {
            text: "⏎ cast"
            color: Config.color("accent", "#f04a32")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 9
          }
        }
      }
    }
  }
}
