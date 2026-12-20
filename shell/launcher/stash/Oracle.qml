import QtQuick
import Quickshell
import "../.."

// Style 3 - Oracle: one answer at a time, large and centered.
Item {
  id: view

  property var host: null
  readonly property var current: view.host ? view.host.current : null

  Column {
    anchors.centerIn: parent
    spacing: 18

    Item {
      anchors.horizontalCenter: parent.horizontalCenter
      width: 190
      height: 190

      Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Config.color("accent", "#f04a32")
      }

      Rectangle {
        anchors.centerIn: parent
        width: 150
        height: 150
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Config.color("islandHairlineStrong", "#4df04a32")
        opacity: 0.5
      }

      Image {
        anchors.centerIn: parent
        width: 84
        height: 84
        source: view.current ? Quickshell.iconPath(view.current.icon, "application-x-executable") : ""
        sourceSize: Qt.size(width, height)
        fillMode: Image.PreserveAspectFit
      }
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: view.current ? view.current.name : "…"
      color: Config.color("foreground", "#e6dfd1")
      font.family: Config.value(Config.font, "display", "DejaVu Serif")
      font.pixelSize: 30
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: "◈ " + (view.host ? view.host.count : 0) + " answers · enter to cast"
      color: Config.color("muted", "#8b918f")
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: 10
      font.letterSpacing: 1
    }
  }

  QueryLine {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 90
    host: view.host
    size: 15
    placeholder: "name the working…"
  }
}
