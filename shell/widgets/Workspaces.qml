import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import ".."

Row {
  id: root
  spacing: Config.value(Config.bar, "workspaceSpacing", 2)

  readonly property string activeMode: Services.workspaceMode
  readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1
  readonly property var toplevels: Hyprland.toplevels ? Hyprland.toplevels.values : []
  readonly property int maxAppIcons: Config.value(Config.bar, "workspaceAppIcons", 3)
  readonly property int appIconSize: Math.round(Config.value(Config.bar, "height", 31) * 0.42)

  readonly property var sorted: {
    var list = Hyprland.workspaces && Hyprland.workspaces.values ? Hyprland.workspaces.values.slice() : []
    list.sort(function(a, b) { return a.id - b.id })
    return list
  }

  function appIdOf(toplevel) {
    if (toplevel.wayland && toplevel.wayland.appId) return toplevel.wayland.appId
    return toplevel.lastIpcObject && toplevel.lastIpcObject.class ? toplevel.lastIpcObject.class : ""
  }

  function windowsOf(id) {
    var out = []
    for (var i = 0; i < root.toplevels.length; i++) {
      var toplevel = root.toplevels[i]
      if (toplevel.workspace && toplevel.workspace.id === id) out.push(toplevel)
    }
    return out
  }

  function windowPidOf(toplevel) {
    return toplevel.lastIpcObject ? toplevel.lastIpcObject.pid : undefined
  }

  // Agent session whose terminal window is this toplevel. Matched by pid, so
  // every window of one multi-window terminal shares the same badge.
  function agentFor(toplevel) {
    var pid = root.windowPidOf(toplevel)
    if (pid === undefined || pid === null) return null
    var list = Services.agents || []
    var found = null
    for (var i = 0; i < list.length; i++) {
      var agent = list[i]
      if (!agent || Number(agent.windowPid) !== Number(pid)) continue
      if (agent.status === "attention") return agent
      if (!found) found = agent
    }
    return found
  }

  // Foreground job state for this toplevel's terminal, from platform/agents.
  function terminalFor(toplevel) {
    var pid = root.windowPidOf(toplevel)
    if (pid === undefined || pid === null) return null
    var list = Services.terminals || []
    for (var i = 0; i < list.length; i++) {
      var terminal = list[i]
      if (terminal && Number(terminal.pid) === Number(pid)) return terminal
    }
    return null
  }

  function modeGlyph(mode) {
    if (mode === "scrolling") return "󰝥"
    if (mode === "floating") return "󰔶"
    return "󱓻"
  }

  function syncWorkspace() {
    Services.workspaceId = root.activeId
    Services.refreshWorkspaceMode()
  }

  function focusWorkspace(id) {
    var ws = String(id)
    if (Hyprland.usingLua)
      Hyprland.dispatch('hl.dsp.focus({ workspace = "' + ws + '" })')
    else
      Hyprland.dispatch("workspace " + ws)
  }

  Component.onCompleted: root.syncWorkspace()
  onActiveIdChanged: root.syncWorkspace()

  Repeater {
    model: root.sorted

    Item {
      id: chip
      required property var modelData
      readonly property bool active: root.activeId === modelData.id
      readonly property var windows: root.windowsOf(modelData.id)

      implicitWidth: content.implicitWidth + 14
      implicitHeight: Math.round(Config.value(Config.bar, "height", 31) * 0.82)

      Rectangle {
        anchors.fill: parent
        visible: hover.containsMouse
        radius: Config.value(Config.bar, "chipRadius", 2)
        color: Config.color("hoverFill", "#14e6dfd1")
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

        Repeater {
          model: chip.windows.slice(0, root.maxAppIcons)

          Item {
            id: appIcon
            required property var modelData
            readonly property var agent: root.agentFor(modelData)
            readonly property var terminal: root.terminalFor(modelData)
            readonly property string status: agent ? String(agent.status || "") : ""
            readonly property bool agentBusy: status === "working"
            readonly property bool attention: status === "attention"
            readonly property bool commandRunning: terminal ? !!terminal.busy : false
            readonly property bool live: agentBusy || attention || commandRunning
            readonly property int pulseDuration: attention ? 320 : (agentBusy ? 650 : 900)
            readonly property real pulseMin: attention ? 0.15 : (agentBusy ? 0.4 : 0.55)

            property real breath: 1
            property real flash: 0
            property bool seenLive: false
            property bool justFinished: false
            property bool pulsing: false

            onLiveChanged: {
              if (live) {
                seenLive = true
                pulsing = true
                pulseTimer.restart()
              } else {
                pulsing = false
                if (seenLive) {
                  seenLive = false
                  justFinished = true
                  doneTimer.restart()
                }
              }
            }

            // A delegate can be born already busy; no change signal will fire.
            Component.onCompleted: {
              appIcon.seenLive = appIcon.live
              if (appIcon.live) {
                appIcon.pulsing = true
                pulseTimer.restart()
              }
            }

            anchors.verticalCenter: parent.verticalCenter
            width: root.appIconSize
            height: root.appIconSize

            Timer {
              id: doneTimer
              interval: 1500
              onTriggered: appIcon.justFinished = false
            }

            // Activity settles into a static tint after a short pulse, so a
            // background session can never leave an endless animation.
            Timer {
              id: pulseTimer
              interval: 5000
              onTriggered: appIcon.pulsing = false
            }

            Text {
              id: appGlyph
              anchors.centerIn: parent
              text: Config.appIcon(root.appIdOf(appIcon.modelData))
              color: appIcon.attention || appIcon.agentBusy
                ? Config.color("accent", "#f04a32")
                : appIcon.commandRunning
                  ? Config.color("brass", "#d6a84b")
                  : appIcon.justFinished && appIcon.flash > 0.5
                    ? Config.color("success", "#56b7a5")
                    : (chip.active ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f"))
              font.family: Config.appIconFamily
              font.pixelSize: root.appIconSize
              Accessible.ignored: true
              opacity: appIcon.attention || appIcon.pulsing ? appIcon.breath : 1
            }

            // Activity: brief breathe. Attention: blink until handled.
            SequentialAnimation on breath {
              running: appIcon.attention || appIcon.pulsing
              loops: Animation.Infinite
              NumberAnimation {
                from: 1; to: appIcon.pulseMin
                duration: appIcon.pulseDuration
                easing.type: Easing.InOutSine
              }
              NumberAnimation {
                from: appIcon.pulseMin; to: 1
                duration: appIcon.pulseDuration
                easing.type: Easing.InOutSine
              }
            }

            // Command finished: two quick flashes.
            SequentialAnimation on flash {
              running: appIcon.justFinished
              NumberAnimation { from: 0; to: 1; duration: 150 }
              NumberAnimation { from: 1; to: 0; duration: 150 }
              NumberAnimation { from: 0; to: 1; duration: 150 }
              NumberAnimation { from: 1; to: 0; duration: 150 }
            }
          }
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          visible: chip.windows.length > root.maxAppIcons
          text: "+"
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: Config.value(Config.font, "size", 12) - 3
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
          if (chip.active) Services.cycleWorkspaceMode()
          else root.focusWorkspace(chip.modelData.id)
        }
      }
    }
  }
}
