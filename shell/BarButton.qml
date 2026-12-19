import QtQuick
import "."

// Small bar control: a glyph (or label) with hover/active fills.
Item {
  id: root

  property string glyph: ""
  property string label: ""
  property bool active: false
  property color textColor: Config.color("foreground", "#ffffff")
  signal clicked()

  implicitWidth: content.implicitWidth + 12
  implicitHeight: Math.round(Config.value(Config.bar, "height", 26) * 0.8)

  Rectangle {
    anchors.fill: parent
    radius: Config.value(Config.bar, "chipRadius", 3)
    color: root.active
      ? Config.color("selectedFill", "#14ffffff")
      : (mouse.containsMouse ? Config.color("hoverFill", "#14ffffff") : "transparent")
  }

  Text {
    id: content
    anchors.centerIn: parent
    text: root.glyph || root.label
    color: root.textColor
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: Config.value(Config.font, "size", 12)
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
