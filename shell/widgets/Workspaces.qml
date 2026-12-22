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
  readonly property int maxAgentMarks: 3
  readonly property int appIconSize: Math.round(Config.value(Config.bar, "height", 31) * 0.42)
  // "provider" replaces the terminal icon with the live agents' brand marks; "off" hides agents.
  readonly property bool showAgents: Config.value(Config.bar, "workspaceAgents", "provider") !== "off"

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

  // Agent sessions in this toplevel's terminal (same pid, includes tmux panes
  // attributed by platform/agents). Every window of one terminal process
  // shares the same sessions.
  function agentsFor(toplevel) {
    var pid = root.windowPidOf(toplevel)
    var out = []
    if (pid === undefined || pid === null) return out
    var list = Services.agents || []
    for (var i = 0; i < list.length; i++) {
      var agent = list[i]
      if (agent && Number(agent.windowPid) === Number(pid)) out.push(agent)
    }
    return out
  }

  // Marks safe to search for in a window title (letters like "A" or "G"
  // would match half the titles in existence).
  function providerTitleMark(id) {
    var glyph = root.providerGlyph(id)
    if (glyph.length >= 2 || (glyph.length === 1 && glyph.charCodeAt(0) > 127)) return glyph
    return ""
  }

  function agentMatches(toplevel, agent) {
    var title = String(toplevel.title || "")
    var mark = root.providerTitleMark(agent.id)
    var name = String(agent.title || "")
    var id = String(agent.id || "")
    var project = String(agent.project || "")
    var identity = (mark && title.indexOf(mark) >= 0) ||
      (name.length >= 6 && title.indexOf(name.slice(0, 24)) >= 0) ||
      (id.length >= 4 && title.toLowerCase().indexOf(id.toLowerCase()) >= 0) ||
      (project.length >= 3 && title.indexOf(project) >= 0)
    if (!identity) return false
    // pi writes its state as the first title character: spinner while working,
    // ○ idle, ✓ done, ✗ error. That separates two pi windows of one process.
    var ts = root.titleStatus(title)
    if (!ts || String(agent.status || "") === "attention") return true
    if (ts === "working") return String(agent.status || "") === "working"
    return String(agent.status || "") !== "working"
  }

  function titleStatus(title) {
    var c = String(title || "").charAt(0)
    if ("⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏".indexOf(c) >= 0) return "working"
    if (c === "○") return "idle"
    if (c === "✓") return "done"
    if (c === "✗") return "error"
    return ""
  }

  // Agents shown on a window: sessions of its process. When a session's mark
  // appears in some window title of that process, only the matching window
  // claims it (so a btop window in the same process stays clean); sessions
  // behind a multiplexer (mark in no title) show on every window of the
  // process. Sorted by start time so marks keep their place.
  function windowAgents(toplevel) {
    if (!root.showAgents) return []
    var list = root.agentsFor(toplevel)
    if (!list.length) return []
    var pid = root.windowPidOf(toplevel)
    var siblings = []
    for (var i = 0; i < root.toplevels.length; i++) {
      if (Number(root.windowPidOf(root.toplevels[i])) === Number(pid)) siblings.push(root.toplevels[i])
    }
    var out = []
    for (var j = 0; j < list.length; j++) {
      var agent = list[j]
      var inTitle = false
      for (var k = 0; k < siblings.length; k++) {
        if (root.agentMatches(siblings[k], agent)) { inTitle = true; break }
      }
      if (inTitle && !root.agentMatches(toplevel, agent)) continue
      out.push(agent)
    }
    out.sort(function(a, b) { return Number(a.started || 0) - Number(b.started || 0) })
    // Several windows of one process are interchangeable: keep one mark per
    // provider per window so the same agent is not drawn on every window.
    if (siblings.length > 1) {
      var seen = ({})
      var unique = []
      for (var m = 0; m < out.length; m++) {
        var key = String(out[m].id || "")
        if (seen[key]) continue
        seen[key] = true
        unique.push(out[m])
      }
      return unique
    }
    return out
  }

  // Brand marks from the bundled Simple Icons font, with a short text glyph
  // fallback for providers it does not ship.
  function providerCode(id) {
    var map = { pi: "f2d4", opencode: "f247", claude: "ec17", gemini: "eeb2", copilot: "ee6a" }
    return map[id] || ""
  }

  function providerGlyph(id) {
    var map = { pi: "π", opencode: "OC", claude: "✳", codex: "</>", gemini: "✦", copilot: "∞", aider: "A", goose: "G", agy: "A" }
    return map[id] || String(id || "?").slice(0, 1).toUpperCase()
  }

  function providerTint(id) {
    var map = { pi: "#F0954A", opencode: "#0FBA82", claude: "#D97857", codex: "#7D99FF", gemini: "#8E9BFF", copilot: "#4DC7AD", aider: "#C7A6FF" }
    return map[id] || Config.color("muted", "#8b918f")
  }

  function providerMark(id) {
    var code = root.providerCode(id)
    if (code && Config.appIconFontReady) {
      var point = parseInt(code, 16)
      if (!isNaN(point)) return { text: String.fromCodePoint(point), brand: true }
    }
    return { text: root.providerGlyph(id), brand: false }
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
            readonly property var agents: root.windowAgents(modelData)
            readonly property bool hasAgents: agents.length > 0
            readonly property var terminal: root.terminalFor(modelData)
            readonly property bool commandRunning: terminal ? !!terminal.busy : false

            property real breath: 1
            property bool pulsing: false
            property bool seenRunning: false
            property bool justFinished: false

            onCommandRunningChanged: {
              if (commandRunning) {
                seenRunning = true
                pulsing = true
                pulseTimer.restart()
              } else {
                pulsing = false
                if (seenRunning) {
                  seenRunning = false
                  justFinished = true
                  iconDoneTimer.restart()
                }
              }
            }

            Component.onCompleted: {
              appIcon.seenRunning = appIcon.commandRunning
              if (appIcon.commandRunning) {
                appIcon.pulsing = true
                pulseTimer.restart()
              }
            }

            anchors.verticalCenter: parent.verticalCenter
            width: appIcon.hasAgents ? markRow.implicitWidth : root.appIconSize
            height: root.appIconSize

            // Command activity settles into a static tint after a short pulse,
            // so a long build never leaves an endless animation.
            Timer {
              id: pulseTimer
              interval: 5000
              onTriggered: appIcon.pulsing = false
            }

            Timer {
              id: iconDoneTimer
              interval: 1500
              onTriggered: appIcon.justFinished = false
            }

            // One provider mark per agent in this terminal: replaces the app
            // icon. Each mark animates by its own session state.
            Row {
              id: markRow
              visible: appIcon.hasAgents
              anchors.verticalCenter: parent.verticalCenter
              spacing: 3

              Repeater {
                model: Math.min(appIcon.agents.length, root.maxAgentMarks)

                Item {
                  id: agentMark
                  required property int index
                  readonly property var agent: appIcon.agents[index] || null
                  readonly property string status: agent ? String(agent.status || "") : ""
                  readonly property bool working: status === "working"
                  readonly property bool attention: status === "attention"
                  readonly property var mark: agent ? root.providerMark(agent.id) : ({ text: "", brand: false })
                  readonly property color tint: agent ? root.providerTint(agent.id) : Config.color("muted", "#8b918f")

                  property real breath: 1

                  anchors.verticalCenter: parent.verticalCenter
                  width: root.appIconSize
                  height: root.appIconSize

                  Rectangle {
                    id: agentRing
                    anchors.centerIn: parent
                    visible: agentMark.attention
                    width: root.appIconSize + 6
                    height: width
                    radius: width / 2
                    color: "transparent"
                    border.width: 1
                    border.color: agentMark.tint
                    opacity: 0.7

                    ParallelAnimation {
                      running: agentMark.attention
                      loops: Animation.Infinite
                      NumberAnimation { target: agentRing; property: "scale"; from: 0.8; to: 1.25; duration: 1100; easing.type: Easing.OutCubic }
                      NumberAnimation { target: agentRing; property: "opacity"; from: 0.65; to: 0; duration: 1100; easing.type: Easing.OutCubic }
                    }
                  }

                  Text {
                    anchors.centerIn: parent
                    text: agentMark.mark.text
                    color: agentMark.tint
                    font.family: agentMark.mark.brand
                      ? Config.appIconFamily
                      : Config.value(Config.font, "family", "monospace")
                    font.pixelSize: !agentMark.mark.brand && agentMark.mark.text.length > 1
                      ? Math.round(root.appIconSize * 0.7)
                      : root.appIconSize
                    font.bold: !agentMark.mark.brand
                    Accessible.ignored: true
                    opacity: agentMark.attention ? 1 : (agentMark.working ? agentMark.breath : 1)
                  }

                  SequentialAnimation on breath {
                    running: agentMark.working
                    loops: Animation.Infinite
                    NumberAnimation { from: 1; to: 0.5; duration: 700; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.5; to: 1; duration: 700; easing.type: Easing.InOutSine }
                  }
                }
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: appIcon.agents.length > root.maxAgentMarks
                text: "+"
                color: Config.color("muted", "#8b918f")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: Config.value(Config.font, "size", 12) - 3
              }
            }

            // Plain app icon when the terminal runs no agent.
            Text {
              visible: !appIcon.hasAgents
              anchors.centerIn: parent
              text: Config.appIcon(root.appIdOf(appIcon.modelData))
              color: appIcon.commandRunning
                ? Config.color("brass", "#d6a84b")
                : appIcon.justFinished
                  ? Config.color("success", "#56b7a5")
                  : (chip.active ? Config.color("foreground", "#e6dfd1") : Config.color("muted", "#8b918f"))
              font.family: Config.appIconFamily
              font.pixelSize: root.appIconSize
              Accessible.ignored: true
              opacity: appIcon.pulsing ? appIcon.breath : 1
            }

            SequentialAnimation on breath {
              running: appIcon.pulsing
              loops: Animation.Infinite
              NumberAnimation { from: 1; to: 0.55; duration: 900; easing.type: Easing.InOutSine }
              NumberAnimation { from: 0.55; to: 1; duration: 900; easing.type: Easing.InOutSine }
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
