import QtQuick
import "."

// Shared card surface for every popup and menu. Spacing tokens here keep
// paddings, icon boxes and text baselines identical across all of them.
Rectangle {
  readonly property int contentPadding: Config.value(Config.window, "padding", 14)
  readonly property int rowPadding: Config.value(Config.window, "rowPadding", 8)
  readonly property int iconSize: Config.value(Config.window, "iconSize", 18)
  readonly property int iconGap: Config.value(Config.window, "iconGap", 10)
  readonly property int rowHeight: Config.value(Config.window, "rowHeight", 30)
  readonly property int textInset: rowPadding + iconSize + iconGap

  radius: 0
  color: Config.color("cardBackground", "#f2191919")
  border.width: 1
  border.color: Config.color("cardBorder", "#40ffffff")
}
