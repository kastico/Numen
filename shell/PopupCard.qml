import QtQuick
import "."

// Shared card surface for popups (launcher, menu).
Rectangle {
  radius: 0
  color: Config.color("cardBackground", "#f2191919")
  border.width: 1
  border.color: Config.color("cardBorder", "#40ffffff")
}
