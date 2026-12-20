import QtQuick
import Quickshell
import ".."
import "."

// Style 1 - Mosaic (default): one big chosen shard on the left, everything
// else as a tight mosaic of sigils on the right.
Item {
  id: view

  property var host: null
  readonly property var current: view.host ? view.host.current : null
  readonly property var others: view.host
    ? view.host.results.filter(function(entry, index) { return index !== view.host.selected })
    : []

  PopupCard {
    id: card
    anchors.centerIn: parent
    width: 680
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

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
      }

      Row {
        width: parent.width
        spacing: 16

        // ----- The chosen shard -----
        Column {
          width: 196
          spacing: 8

          Rectangle {
            width: parent.width
            height: 128
            radius: 16
            color: Config.color("islandSurface", "#12e6dfd1")
            border.width: 1
            border.color: Config.color("accent", "#f04a32")

            Rectangle {
              anchors.centerIn: parent
              width: 104
              height: 104
              radius: width / 2
              color: "transparent"
              border.width: 1
              border.color: Config.color("accent", "#f04a32")
              opacity: 0.25
            }

            Image {
              anchors.centerIn: parent
              width: 72
              height: 72
              visible: view.current && String(view.current.icon || "") !== ""
              source: visible ? Quickshell.iconPath(view.current.icon, "application-x-executable") : ""
              sourceSize: Qt.size(width, height)
              fillMode: Image.PreserveAspectFit
            }

            Text {
              anchors.centerIn: parent
              visible: !view.current || String(view.current.icon || "") === ""
              text: view.current ? String(view.current.glyph || "✦") : ""
              color: Config.color("accent", "#f04a32")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 34
            }
          }

          Text {
            width: parent.width
            text: view.current ? view.current.name : "…"
            color: Config.color("foreground", "#e6dfd1")
            elide: Text.ElideRight
            font.family: Config.value(Config.font, "display", "DejaVu Serif")
            font.pixelSize: 16
          }

          Text {
            width: parent.width
            text: view.current
              ? (view.current.command && view.current.command.length > 0
                ? view.current.command.join(" ")
                : String(view.current.detail || view.current.kind))
              : ""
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

        // ----- Everything else -----
        Flow {
          width: parent.width - 212
          spacing: 6

          Repeater {
            model: view.others.slice(0, 40)

            AppTile {
              entry: modelData
              host: view.host
              iconSize: 22
              showName: false
            }
          }
        }
      }
    }
  }
}
