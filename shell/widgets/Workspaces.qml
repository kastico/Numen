import QtQuick
import Quickshell
import Quickshell.Hyprland
import ".."

Row {
  id: root
  spacing: Config.value(Config.bar, "workspaceSpacing", 4)

  Repeater {
    model: Hyprland.workspaces

    Rectangle {
      id: chip
      required property var modelData
      readonly property bool active: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData.id

      implicitWidth: Math.max(20, label.implicitWidth + 12)
      implicitHeight: Math.round(Config.value(Config.bar, "height", 26) * 0.65)
      radius: Config.value(Config.bar, "radius", 4)
      color: chip.active ? Config.color("accent", "#7aa2f7") : Config.color("surface", "#1f1f1f")

      Text {
        id: label
        anchors.centerIn: parent
        text: chip.modelData.id
        color: chip.active ? Config.color("accentForeground", "#101010") : Config.color("foreground", "#e0e0e0")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: Config.value(Config.font, "size", 11)
      }

      MouseArea {
        anchors.fill: parent
        onClicked: Hyprland.dispatch("workspace " + chip.modelData.id)
      }
    }
  }
}
