import QtQuick

// Native Numen extension. No compatibility layer is needed.
// WidgetHost injects `bar`, `ui` and `notifier` when those properties exist:
//   bar      palette/geometry (barForeground, background, accent, urgent,
//            fontFamily, barSize, vertical, run(command))
//   ui       shared shell state (popups, pinned panels)
//   notifier notification list
Item {
  id: root

  property var bar: null
  property var ui: null
  property var notifier: null

  readonly property color foreground: bar && bar.barForeground !== undefined ? bar.barForeground : "#e6dfd1"
  readonly property color accent: bar && bar.accent !== undefined ? bar.accent : "#f04a32"
  readonly property string fontFamily: bar && bar.fontFamily ? bar.fontFamily : "monospace"
  readonly property int barSize: bar && bar.barSize ? bar.barSize : 31
  readonly property int fontSize: 13

  // Replace this example state with your instrument.
  property int clicks: 0

  implicitWidth: Math.max(24, label.implicitWidth + 18)
  implicitHeight: barSize

  Rectangle {
    anchors.fill: parent
    anchors.margins: 3
    radius: 4
    color: mouse.containsMouse
      ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.16)
      : "transparent"
  }

  Text {
    id: label
    anchors.centerIn: parent
    text: root.clicks === 0 ? "◆" : String(root.clicks)
    color: root.foreground
    font.family: root.fontFamily
    font.pixelSize: root.fontSize
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicks++
  }
}
