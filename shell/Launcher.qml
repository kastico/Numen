import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "."

// Numen Launcher: one keyboard-first surface for everything you can summon -
// installed apps, registry commands (screenshot, settings, session, lenses)
// and the shell's widgets/extensions. Several visual styles share it; the
// style files only draw, every key and action lives here.
//
//   numen ipc call launcher toggle
//   numen ipc call launcher style mosaic|invocation|spellbook|triptych|ticker|orrery|vortex
//   numen ipc call launcher nextStyle
PanelWindow {
  id: launcher

  visible: false
  color: "transparent"
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  property var ui
  readonly property var styles: ["Mosaic", "Invocation", "Spellbook", "Tape", "Ticker", "Orrery", "Vortex"]
  property string styleName: Config.value(Config.launcher, "style", "Mosaic")
  property string query: ""
  property var results: []
  property int selected: 0
  property var actionEntries: []
  property var widgetEntries: []

  readonly property var current: launcher.results.length > 0
    ? launcher.results[Math.max(0, Math.min(launcher.selected, launcher.results.length - 1))]
    : null
  readonly property int count: launcher.results.length

  // ----- Content ------------------------------------------------------------
  function appEntry(app) {
    return {
      kind: "app",
      id: String(app.id || ""),
      name: String(app.name || app.id || ""),
      detail: "",
      icon: String(app.icon || ""),
      glyph: "",
      command: app.command || [],
      app: app
    }
  }

  function actionEntriesFrom(registry) {
    var out = []
    var groups = registry && registry.groups ? registry.groups : []
    for (var i = 0; i < groups.length; i++) {
      var group = groups[i]
      if (!group || group.hidden) continue
      var actions = group.actions || []
      for (var j = 0; j < actions.length; j++) {
        var action = actions[j]
        if (!action || !action.id) continue
        out.push({
          kind: "action",
          id: String(action.id),
          name: String(action.label || action.id),
          detail: String(group.label || ""),
          icon: "",
          glyph: String(action.glyph || "✦"),
          command: [],
          app: null
        })
      }
    }
    return out
  }

  function widgetEntriesFrom(data) {
    var out = []
    var list = data && data.available ? data.available : []
    for (var i = 0; i < list.length; i++) {
      var widget = list[i]
      if (!widget || !widget.id) continue
      out.push({
        kind: "widget",
        id: String(widget.id),
        name: String(widget.title || widget.id),
        detail: String(widget.kind || ""),
        icon: "",
        glyph: widget.kind === "extension" ? "❖" : "▦",
        command: [],
        app: null
      })
    }
    return out
  }

  function kindRank(kind) {
    return kind === "app" ? 0 : (kind === "action" ? 1 : 2)
  }

  // Subsequence score: every query character must appear in order; earlier,
  // contiguous and word-start matches rank higher.
  function score(text, q) {
    var hay = String(text || "").toLowerCase()
    if (q === "") return 0
    var at = 0
    var points = 0
    var streak = 0
    for (var i = 0; i < q.length; i++) {
      var hit = hay.indexOf(q[i], at)
      if (hit < 0) return -1
      streak = hit === at ? streak + 1 : 0
      points += streak * 2 + (hit === 0 ? 4 : 0) - Math.min(hit - at, 10)
      at = hit + 1
    }
    return points - hay.length * 0.1
  }

  function filter(text, keepSelection) {
    var q = String(text || "").trim().toLowerCase()
    var all = []

    var apps = DesktopEntries.applications && DesktopEntries.applications.values ? DesktopEntries.applications.values : []
    for (var i = 0; i < apps.length; i++)
      if (apps[i] && !apps[i].noDisplay) all.push(launcher.appEntry(apps[i]))

    all = all.concat(launcher.actionEntries).concat(launcher.widgetEntries)

    var scored = []
    for (var j = 0; j < all.length; j++) {
      var entry = all[j]
      var rank = launcher.score(entry.name + " " + entry.detail + " " + entry.kind, q)
      if (rank >= 0) scored.push({ entry: entry, rank: rank })
    }
    scored.sort(function(a, b) {
      return b.rank - a.rank
        || launcher.kindRank(a.entry.kind) - launcher.kindRank(b.entry.kind)
        || String(a.entry.name || "").localeCompare(String(b.entry.name || ""))
    })

    launcher.results = scored.slice(0, 120).map(function(scored) { return scored.entry })
    launcher.selected = keepSelection
      ? Math.min(launcher.selected, Math.max(0, launcher.results.length - 1))
      : 0
  }

  function move(delta) {
    if (launcher.results.length === 0) return
    launcher.selected = (launcher.selected + delta + launcher.results.length) % launcher.results.length
  }

  function popupFor(id) {
    switch (id) {
    case "Audio": return "audio"
    case "Network": return "network"
    case "Bluetooth": return "bluetooth"
    case "Notifications": return "notifications"
    case "System": return "system"
    case "Display": return "display"
    case "AiUsage": return "ai"
    case "Sandboxes": return "sandboxes"
    default: return ""
    }
  }

  function launch(entry) {
    if (!entry) return
    launcher.close()
    if (entry.kind === "app" && entry.app) {
      Quickshell.execDetached(entry.command && entry.command.length > 0
        ? entry.command
        : ["gtk-launch", entry.app.id])
    } else if (entry.kind === "action") {
      Quickshell.execDetached([Config.platformDir + "/action", "run", entry.id])
    } else if (entry.kind === "widget") {
      var popup = launcher.popupFor(entry.id)
      if (popup !== "" && launcher.ui) launcher.ui.openPopup(popup)
      else Config.ipc("island", "extension", entry.id)
    }
  }

  // ----- Window and input ---------------------------------------------------
  function refreshSources() {
    if (!actionProc.running) actionProc.running = true
    if (!widgetsProc.running) widgetsProc.running = true
  }

  function open() {
    input.text = ""
    launcher.query = ""
    launcher.filter("")
    launcher.visible = true
    launcher.refreshSources()
    Qt.callLater(function() { input.forceActiveFocus() })
  }

  function close() { launcher.visible = false }
  function toggle() { if (launcher.visible) launcher.close(); else launcher.open() }

  function setStyle(name) {
    var wanted = String(name || "").toLowerCase()
    for (var i = 0; i < launcher.styles.length; i++)
      if (launcher.styles[i].toLowerCase() === wanted) launcher.styleName = launcher.styles[i]
  }

  function stepStyle(delta) {
    var index = launcher.styles.indexOf(launcher.styleName)
    var count = launcher.styles.length
    launcher.styleName = launcher.styles[(index + delta + count) % count]
  }

  Component.onCompleted: {
    launcher.setStyle(launcher.styleName)
    if (launcher.styles.indexOf(launcher.styleName) < 0) launcher.styleName = launcher.styles[0]
  }

  IpcHandler {
    target: "launcher"

    function toggle(): void { launcher.toggle() }
    function open(): void { launcher.open() }
    function close(): void { launcher.close() }
    function style(name: string): void { launcher.setStyle(name) }
    function nextStyle(): void { launcher.stepStyle(1) }
    function prevStyle(): void { launcher.stepStyle(-1) }
  }

  Process {
    id: actionProc
    command: [Config.platformDir + "/action", "list"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          launcher.actionEntries = launcher.actionEntriesFrom(JSON.parse(text))
          launcher.filter(launcher.query, true)
        } catch (e) {
          console.warn("Numen Launcher: invalid action registry")
        }
      }
    }
  }

  Process {
    id: widgetsProc
    command: [Config.platformDir + "/island-widgets", "list"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          launcher.widgetEntries = launcher.widgetEntriesFrom(JSON.parse(text))
          launcher.filter(launcher.query, true)
        } catch (e) {
          console.warn("Numen Launcher: invalid widget list")
        }
      }
    }
  }

  Rectangle {
    anchors.fill: parent
    color: Config.color("scrim", "#80191919")
  }

  MouseArea {
    anchors.fill: parent
    onClicked: launcher.close()
  }

  // Invisible, but it owns every keystroke. Styles draw the query themselves.
  TextInput {
    id: input
    width: 1
    height: 1
    opacity: 0
    onTextChanged: {
      launcher.query = text
      launcher.filter(text)
    }
    Keys.onPressed: function(event) {
      if (event.key === Qt.Key_Escape) {
        launcher.close()
        event.accepted = true
      } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Right) {
        launcher.move(1)
        event.accepted = true
      } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Left) {
        launcher.move(-1)
        event.accepted = true
      } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
        // Shift+Tab arrives as Backtab, not Tab with a modifier.
        var back = event.key === Qt.Key_Backtab || (event.modifiers & Qt.ShiftModifier)
        if (event.modifiers & Qt.ControlModifier) launcher.stepStyle(back ? -1 : 1)
        else launcher.move(back ? -1 : 1)
        event.accepted = true
      } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
        launcher.launch(launcher.current)
        event.accepted = true
      }
    }
  }

  Loader {
    anchors.fill: parent
    source: "launcher/" + launcher.styleName + ".qml"
    onLoaded: if (item) item.host = launcher
  }

  // Which style is showing, and how to move to the next one.
  Text {
    z: 10
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.margins: 14
    text: (launcher.styles.indexOf(launcher.styleName) + 1) + "/" + launcher.styles.length
      + " · " + launcher.styleName + " · ctrl+tab"
    color: Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 9
    opacity: 0.75
  }
}
