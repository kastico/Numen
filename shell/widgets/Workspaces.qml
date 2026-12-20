import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import ".."

Row {
  id: root
  spacing: Config.value(Config.bar, "workspaceSpacing", 2)

  property string activeMode: "dwindle"
  readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1

  readonly property var sorted: {
    var list = Hyprland.workspaces.values.slice()
    list.sort(function(a, b) { return a.id - b.id })
    return list
  }

  function modeGlyph(mode) {
    if (mode === "scrolling") return "󰝥"
    if (mode === "floating") return "󰔶"
    return "󱓻"
  }

  function refreshMode() {
    if (root.activeId < 0 || modeProc.running) return
    modeProc.command = [Config.platformDir + "/workspace-mode", "current", String(root.activeId)]
    modeProc.running = true
  }

  function cycleMode() {
    if (root.activeId < 0 || cycleProc.running) return
    cycleProc.command = [Config.platformDir + "/workspace-mode", "cycle", String(root.activeId)]
    cycleProc.running = true
  }

  function focusWorkspace(id) {
    var ws = String(id)
    if (Hyprland.usingLua)
      Hyprland.dispatch('hl.dsp.focus({ workspace = "' + ws + '" })')
    else
      Hyprland.dispatch("workspace " + ws)
  }

  Component.onCompleted: root.refreshMode()
  onActiveIdChanged: root.refreshMode()

  Timer {
    interval: 4000
    running: true
    repeat: true
    onTriggered: root.refreshMode()
  }

  Process {
    id: modeProc
    stdout: StdioCollector {
      onStreamFinished: {
        var mode = text.trim()
        if (mode) root.activeMode = mode
      }
    }
  }

  Process {
    id: cycleProc
    stdout: StdioCollector {
      onStreamFinished: {
        var mode = text.trim()
        if (mode) root.activeMode = mode
      }
    }
  }

  Repeater {
    model: root.sorted

    Rectangle {
      id: chip
      required property var modelData
      readonly property bool active: root.activeId === modelData.id

      implicitWidth: Math.max(20, label.implicitWidth + 12)
      implicitHeight: Math.round(Config.value(Config.bar, "height", 26) * 0.72)
      radius: Config.value(Config.bar, "chipRadius", 3)
      color: hover.containsMouse ? Config.color("hoverFill", "#14ffffff") : "transparent"

      Text {
        id: label
        anchors.centerIn: parent
        text: chip.active ? root.modeGlyph(root.activeMode) : chip.modelData.id
        color: Config.color("foreground", "#ffffff")
        font.family: Config.value(Config.font, "family", "monospace")
        font.pixelSize: chip.active
          ? Config.value(Config.font, "size", 12) + 1
          : Config.value(Config.font, "size", 12)
      }

      MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          if (chip.active) root.cycleMode()
          else root.focusWorkspace(chip.modelData.id)
        }
      }
    }
  }
}
