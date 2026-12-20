import QtQuick
import ".."
import "."

// Style 2 - Invocation: a strip at the bottom edge. The chosen entry sits
// dead center under a hairline, the neighbours slide around it.
Item {
  id: view

  property var host: null

  readonly property int windowSize: 7
  readonly property int start: view.host
    ? Math.max(0, Math.min(view.host.selected - 3, view.host.count - view.windowSize))
    : 0
  readonly property var slice: view.host ? view.host.results.slice(view.start, view.start + view.windowSize) : []
  readonly property int centerIndex: view.host ? view.host.selected - view.start : 0

  PopupCard {
    id: card
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 44
    width: 640
    height: content.implicitHeight + card.contentPadding * 2

    Column {
      id: content
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.margins: card.contentPadding
      spacing: 10

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: view.host && view.host.current ? view.host.current.name : "…"
        color: Config.color("foreground", "#e6dfd1")
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 17
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: view.host && view.host.current
          ? String(view.host.current.detail || view.host.current.kind)
          : ""
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 9
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
        opacity: 0.6
      }

      Item {
        width: parent.width
        height: 58
        clip: true

        Row {
          spacing: 8
          y: (parent.height - 52) / 2
          x: parent.width / 2 - (view.centerIndex * (64 + 8) + 32)
          Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

          Repeater {
            model: view.slice

            Item {
              width: 64
              height: 52

              AppTile {
                anchors.centerIn: parent
                entry: modelData
                host: view.host
                showName: false
                iconSize: index === view.centerIndex ? 34 : 20
              }
            }
          }
        }

        Rectangle {
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.top: parent.top
          width: 1
          height: 5
          color: Config.color("accent", "#f04a32")
        }
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
        opacity: 0.6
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
