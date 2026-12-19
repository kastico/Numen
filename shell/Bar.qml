import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "."

PanelWindow {
  id: bar
  required property var modelData
  screen: modelData

  readonly property int gap: Config.value(Config.bar, "spacing", 10)

  anchors { top: true; left: true; right: true }
  implicitHeight: Config.value(Config.bar, "height", 26)
  color: Config.color("barBackground", "#cc101010")
  exclusionMode: ExclusionMode.Auto

  RowLayout {
    anchors.fill: parent
    anchors.leftMargin: Config.value(Config.bar, "padding", 8)
    anchors.rightMargin: Config.value(Config.bar, "padding", 8)
    spacing: bar.gap

    WidgetRow {
      widgets: Config.value(Config.bar, "left", [])
      gap: bar.gap
    }

    Item { Layout.fillWidth: true }

    WidgetRow {
      widgets: Config.value(Config.bar, "center", [])
      gap: bar.gap
    }

    Item { Layout.fillWidth: true }

    WidgetRow {
      widgets: Config.value(Config.bar, "right", [])
      gap: bar.gap
    }
  }
}
