import QtQuick
import Quickshell
import Quickshell.Hyprland
import ".."

Row {
  id: root
  spacing: Config.value(Config.bar, "workspaceSpacing", 2)

  readonly property var sorted: {
    var list = Hyprland.workspaces.values.slice()
    list.sort(function(a, b) { return a.id - b.id })
    return list
  }

  Repeater {
    model: root.sorted

    Rectangle {
      id: chip
      required property var modelData
      readonly property bool active: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData.id

      implicitWidth: Math.max(20, label.implicitWidth + 12)
      implicitHeight: Math.round(Config.value(Config.bar, "height", 26) * 0.65)
      radius: Config.value(Config.bar, "chipRadius", 3)
      color: chip.active ? Config.color("activeWorkspace", "#ffffff") : "transparent"

      Text {
        id: label
        anchors.centerIn: parent
        text: chip.modelData.id
        color: chip.active
          ? Config.color("activeWorkspaceText", "#191919")
          : Config.color("foreground", "#ffffff")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: Config.value(Config.font, "size", 12)
      }

      MouseArea {
        anchors.fill: parent
        onClicked: Hyprland.dispatch("workspace " + chip.modelData.id)
      }
    }
  }
}
