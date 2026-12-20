import QtQuick
import ".."

// Layout 3 - Split: results on the left, the chosen entry spelled out on the
// right.
Item {
  id: view

  property var host: null
  readonly property int preferredWidth: 860
  readonly property var current: view.host ? view.host.current : null
  implicitHeight: columns.implicitHeight

  Row {
    id: columns
    width: parent.width
    spacing: 16

    Column {
      width: parent.width * 0.58
      spacing: 10

      Text {
        text: view.host ? view.host.pageTitle : ""
        color: Config.color("foreground", "#e6dfd1")
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 18
      }

      QueryBox {
        width: parent.width
        host: view.host
      }

      ResultList {
        host: view.host
      }
    }

    Rectangle {
      width: 1
      height: parent.height
      color: Config.color("border", "#2a3035")
    }

    Column {
      width: parent.width - (parent.width * 0.58) - 17
      spacing: 10

      Item {
        width: 72
        height: 72

        Rectangle {
          anchors.fill: parent
          radius: 16
          color: Config.color("islandSurface", "#12e6dfd1")
          border.width: 1
          border.color: Config.color("islandHairline", "#26f04a32")
        }

        Image {
          anchors.centerIn: parent
          width: 44
          height: 44
          visible: view.current && view.current.image !== undefined
          source: visible ? view.current.image : ""
          sourceSize: Qt.size(width, height)
          fillMode: Image.PreserveAspectFit
        }

        Text {
          anchors.centerIn: parent
          visible: !(view.current && view.current.image !== undefined)
          text: view.current ? (view.current.icon || "✦") : "✦"
          color: Config.color("accent", "#f04a32")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 26
        }
      }

      Text {
        width: parent.width
        text: view.current ? view.current.label : ""
        color: Config.color("foreground", "#e6dfd1")
        wrapMode: Text.WordWrap
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 17
      }

      Text {
        width: parent.width
        text: view.current && view.current.hint ? view.current.hint : ""
        color: Config.color("muted", "#8b918f")
        wrapMode: Text.WordWrap
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 10
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
        opacity: 0.6
      }

      Text {
        text: "⏎ act · tab moves · esc backs out"
        color: Config.color("accent", "#f04a32")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 9
      }
    }
  }
}
