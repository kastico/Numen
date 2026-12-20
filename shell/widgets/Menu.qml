import QtQuick
import ".."

// Numen menu button: the sigil sits at the far left of the bar.
Item {
  id: root

  property var ui

  implicitWidth: 22
  implicitHeight: Math.round(Config.value(Config.bar, "height", 31) * 0.78)

  Rectangle {
    anchors.fill: parent
    visible: mouse.containsMouse || (root.ui && root.ui.workbench && root.ui.workbench.visible)
    radius: Config.value(Config.bar, "chipRadius", 3)
    color: Config.color("selectedFill", "#26f04a32")
  }

  NumenMark {
    anchors.centerIn: parent
    size: 13
    color: Config.color("accent", "#f04a32")
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      var point = root.mapToItem(null, root.width / 2, root.height)
      if (root.ui && root.ui.workbench) root.ui.workbench.toggleFromBar(point.x, point.y)
      else Config.ipc("workbench", "toggle")
    }
  }
}
