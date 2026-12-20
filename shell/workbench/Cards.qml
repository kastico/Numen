import QtQuick
import ".."

// Layout 5 - Cards: intent groups as a grid of cards on the left, results on
// the right.
Item {
  id: view

  property var host: null
  readonly property int preferredWidth: 820
  implicitHeight: columns.implicitHeight

  Row {
    id: columns
    width: parent.width
    spacing: 16

    Grid {
      width: 216
      columns: 2
      spacing: 6

      Repeater {
        model: view.host ? view.host.railGroups : []

        Rectangle {
          id: groupCard
          required property var modelData
          readonly property bool current: view.host && view.host.group === groupCard.modelData.id

          width: (216 - 6) / 2
          height: 62
          radius: 10
          color: groupHover.containsMouse && !groupCard.current
            ? Config.color("hoverFill", "#14e6dfd1")
            : (groupCard.current ? Config.color("selectedFill", "#26f04a32") : Config.color("islandSurface", "#12e6dfd1"))
          border.width: 1
          border.color: groupCard.current
            ? Config.color("accent", "#f04a32")
            : Config.color("border", "#2a3035")

          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 12
            text: groupCard.modelData.glyph || ""
            color: groupCard.current ? Config.color("accent", "#f04a32") : Config.color("muted", "#8b918f")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 16
          }

          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 9
            width: parent.width - 10
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: groupCard.modelData.label || ""
            color: groupCard.current ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f")
            font.family: Config.value(Config.font, "display", "DejaVu Serif")
            font.pixelSize: 11
          }

          MouseArea {
            id: groupHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (view.host) view.host.setGroup(groupCard.modelData.id)
          }
        }
      }
    }

    Column {
      width: parent.width - 232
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
  }
}
