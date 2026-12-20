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
    var list = Hyprland.workspaces && Hyprland.workspaces.values ? Hyprland.workspaces.values.slice() : []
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

    Item {
      id: chip
      required property var modelData
      readonly property bool active: root.activeId === modelData.id

      implicitWidth: content.implicitWidth + 14
      implicitHeight: Math.round(Config.value(Config.bar, "height", 26) * 0.82)

      Rectangle {
        anchors.fill: parent
        radius: Config.value(Config.bar, "chipRadius", 2)
        color: hover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent"
      }

      Row {
        id: content
        anchors.centerIn: parent
        spacing: 4

        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: chip.modelData.id
          color: chip.active
            ? Config.color("foreground", "#e6dfd1")
            : (hover.containsMouse ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f"))
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: Config.value(Config.font, "size", 12)
          font.bold: chip.active
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          visible: chip.active
          text: root.modeGlyph(root.activeMode)
          color: Config.color("accent", "#f04a32")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: Config.value(Config.font, "size", 12)
        }
      }

      Rectangle {
        visible: chip.active
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: Math.max(10, parent.width - 8)
        height: 2
        radius: 1
        color: Config.color("accent", "#f04a32")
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
