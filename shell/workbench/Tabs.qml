import QtQuick
import ".."

// Layout 2 - Tabs: intent groups as a horizontal tab strip, results below.
Item {
  id: view

  property var host: null
  readonly property int preferredWidth: 720
  implicitHeight: column.implicitHeight

  Column {
    id: column
    width: parent.width
    spacing: 8

    Row {
      spacing: 2

      Repeater {
        model: view.host ? view.host.railGroups : []

        Rectangle {
          id: tab
          required property var modelData
          readonly property bool current: view.host && view.host.group === tab.modelData.id

          width: tabLabel.implicitWidth + 22
          height: 28
          radius: 3
          color: tabHover.containsMouse && !tab.current
            ? Config.color("hoverFill", "#14e6dfd1")
            : (tab.current ? Config.color("selectedFill", "#26f04a32") : "transparent")

          Text {
            id: tabLabel
            anchors.centerIn: parent
            text: (tab.modelData.glyph ? tab.modelData.glyph + " " : "") + (tab.modelData.label || "")
            color: tab.current ? Config.color("accent", "#f04a32") : Config.color("muted", "#8b918f")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 11
            font.bold: tab.current
          }

          MouseArea {
            id: tabHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (view.host) view.host.setGroup(tab.modelData.id)
          }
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
      height: 34

      Text {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        text: view.host ? view.host.pageTitle : ""
        color: Config.color("foreground", "#e6dfd1")
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 18
      }

      Text {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: view.host ? view.host.pageHint : ""
        color: Config.color("muted", "#8b918f")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: 10
      }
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
