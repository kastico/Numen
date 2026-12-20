import QtQuick
import Quickshell
import "."

// Minimal `bar` host exposed to Omarchy-style extensions loaded from
// ~/.config/numen/extensions. Supplies Numen's palette and geometry, and
// harmless no-ops for host calls that plugins guard; Omarchy shell services
// are not present.
QtObject {
  property var ui
  readonly property color foreground: Config.color("foreground", "#e6dfd1")
  readonly property color background: Config.color("barBackground", "#0e1114")
  readonly property color barForeground: foreground
  readonly property color barBackground: background
  readonly property color accent: Config.color("accent", "#f04a32")
  readonly property color urgent: Config.color("urgent", "#e05a3a")
  readonly property color warning: Config.color("warning", "#c9893f")
  readonly property color success: Config.color("success", "#56b7a5")
  readonly property string fontFamily: Config.value(Config.font, "family", "monospace")
  readonly property real fontSize: Config.value(Config.font, "size", 12)
  readonly property bool vertical: false
  readonly property int barSize: Config.value(Config.bar, "height", 31)
  readonly property bool foregroundAnimationEnabled: false
  readonly property string position: "top"
  readonly property int sizeHorizontal: barSize
  readonly property int sizeVertical: barSize
  readonly property int iconSlot: 27
  readonly property int iconFont: Config.value(Config.font, "size", 12)
  readonly property int iconSize: Math.min(16, Config.value(Config.font, "size", 12))
  readonly property int statusSlot: 21
  property var events: []
  property QtObject shell: null

  function run(command) { Quickshell.execDetached(["sh", "-c", String(command)]) }
  function showTooltip() {}
  function hideTooltip() {}
  function registerClickTarget() {}
  function unregisterClickTarget() {}
  function moduleWidgets() { return [] }
  function switchPanelFrom() { return false }
}
