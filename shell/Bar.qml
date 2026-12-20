import QtQuick
import Quickshell
import Quickshell.Wayland
import "."

PanelWindow {
  id: bar
  required property var modelData
  screen: modelData

  property var ui
  property var notifier

  readonly property int gap: Config.value(Config.bar, "spacing", 6)
  readonly property int padding: Config.value(Config.bar, "padding", 8)

  anchors { top: true; left: true; right: true }
  implicitHeight: Config.value(Config.bar, "height", 26)
  color: Config.color("barBackground", "#0e1114")
  exclusionMode: ExclusionMode.Auto

  Rectangle {
    anchors.bottom: parent.bottom
    width: parent.width
    height: 1
    color: Config.color("barHairline", "#33f04a32")
  }

  Item {
    anchors.fill: parent
    anchors.leftMargin: bar.padding
    anchors.rightMargin: bar.padding

    WidgetRow {
      id: leftRow
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      ui: bar.ui
      notifier: bar.notifier
      widgets: Config.value(Config.bar, "left", [])
      gap: bar.gap
    }

    WidgetRow {
      id: centerRow
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.verticalCenter: parent.verticalCenter
      ui: bar.ui
      notifier: bar.notifier
      widgets: Config.value(Config.bar, "center", [])
      gap: bar.gap
    }

    WidgetRow {
      id: rightRow
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      ui: bar.ui
      notifier: bar.notifier
      widgets: Config.value(Config.bar, "right", [])
      gap: bar.gap
    }
  }
}
