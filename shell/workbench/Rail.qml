import QtQuick
import ".."

// Layout 1 - Rail: the classic. Intent groups down the left, results right.
Item {
  id: view

  property var host: null
  readonly property int preferredWidth: 780
  implicitHeight: main.implicitHeight

  Item {
    id: main
    width: parent.width
    height: Math.max(sidebar.implicitHeight, right.implicitHeight)

    Column {
      id: sidebar
      width: view.host ? view.host.sidebarWidth : 196
      spacing: 2

      Item {
        width: parent.width
        height: 46

        Row {
          anchors.verticalCenter: parent.verticalCenter
          anchors.left: parent.left
          anchors.leftMargin: 8
          spacing: 8

          NumenMark { width: 14; height: 14; size: 14; color: Config.color("accent", "#f04a32") }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "NUMEN"
            color: Config.color("accent", "#f04a32")
            font.family: Config.value(Config.font, "display", "DejaVu Serif")
            font.pixelSize: 13
            font.letterSpacing: 2
          }
        }
      }

      Repeater {
        model: view.host ? view.host.railGroups : []

        Rectangle {
          id: groupRow
          required property var modelData
          readonly property bool current: view.host && view.host.group === groupRow.modelData.id

          width: sidebar.width
          height: 40
          radius: 2
          color: hover.containsMouse && !groupRow.current
            ? Config.color("hoverFill", "#14e6dfd1")
            : (groupRow.current ? Config.color("selectedFill", "#26f04a32") : "transparent")

          Rectangle {
            visible: groupRow.current
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 2
            height: 22
            color: Config.color("accent", "#f04a32")
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 12
            width: 18
            horizontalAlignment: Text.AlignHCenter
            text: groupRow.modelData.glyph || ""
            color: groupRow.current ? Config.color("accent", "#f04a32") : Config.color("muted", "#8b918f")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 15
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 38
            text: groupRow.modelData.label || ""
            color: groupRow.current ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f")
            font.family: Config.value(Config.font, "display", "DejaVu Serif")
            font.pixelSize: 15
          }

          MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (view.host) view.host.setGroup(groupRow.modelData.id)
          }
        }
      }

      Item { width: parent.width; height: 20 }

      Text {
        width: parent.width - 16
        anchors.left: parent.left
        anchors.leftMargin: 8
        wrapMode: Text.WordWrap
        text: "Type to filter · Tab groups · Enter acts · Esc backs out."
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 9
        opacity: 0.7
      }
    }

    Rectangle {
      id: divider
      anchors.top: parent.top
      x: sidebar.width
      width: 1
      height: main.height
      color: Config.color("border", "#2a3035")
    }

    Column {
      id: right
      anchors.top: parent.top
      x: sidebar.width + 21
      width: main.width - sidebar.width - 21
      spacing: 10

      Text {
        text: view.host ? view.host.pageTitle : ""
        color: Config.color("foreground", "#e6dfd1")
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 20
      }

      Text {
        text: view.host ? view.host.pageHint : ""
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 11
      }

      QueryBox {
        width: parent.width
        host: view.host
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#2a3035")
      }

      ResultList {
        host: view.host
      }
    }
  }
}
