import QtQuick
import ".."

// Numen menu button: the sigil sits at the far left of the bar.
Item {
  id: root

  implicitWidth: 22
  implicitHeight: Math.round(Config.value(Config.bar, "height", 26) * 0.78)

  Rectangle {
    anchors.fill: parent
    radius: Config.value(Config.bar, "chipRadius", 3)
    color: mouse.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent"
  }

  NumenMark {
    anchors.centerIn: parent
    size: 13
    color: Config.color("accent", "#d6a84b")
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: Config.ipc("workbench", "toggle")
  }
}
