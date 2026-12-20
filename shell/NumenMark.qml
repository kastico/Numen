import QtQuick
import "."

// Numen's bar sigil: a faceted alchemical diamond with a center point.
Item {
  id: root

  property color color: Config.color("accent", "#d6a84b")
  property real size: 14

  implicitWidth: root.size
  implicitHeight: root.size

  Rectangle {
    width: Math.round(root.size * 0.64)
    height: width
    anchors.centerIn: parent
    rotation: 45
    radius: 1
    color: "transparent"
    border.width: 1.3
    border.color: root.color
  }

  Rectangle {
    width: Math.round(root.size * 0.26)
    height: width
    radius: width / 2
    anchors.centerIn: parent
    color: root.color
  }

  Rectangle {
    width: Math.round(root.size * 0.44)
    height: 1
    anchors.centerIn: parent
    color: root.color
  }

  Rectangle {
    width: 1
    height: Math.round(root.size * 0.44)
    anchors.centerIn: parent
    color: root.color
  }
}
