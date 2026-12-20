import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "."

// Numen Launcher: one keyboard-first surface with several visual styles to
// try out. The files in launcher/ only draw; every key, filter and launch
// lives here.
//
//   numen ipc call launcher style grimoire|invocation|oracle|circle|ledger
//   numen ipc call launcher toggle
PanelWindow {
  id: launcher

  visible: false
  color: "transparent"
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  readonly property var styles: ["Grimoire", "Invocation", "Oracle", "Circle", "Ledger", "Codex", "Cascade", "Rune", "Dial", "Mosaic"]
  property string styleName: Config.value(Config.launcher, "style", "Grimoire")
  property string query: ""
  property var results: []
  property int selected: 0

  readonly property var current: launcher.results.length > 0
    ? launcher.results[Math.max(0, Math.min(launcher.selected, launcher.results.length - 1))]
    : null
  readonly property int count: launcher.results.length

  // Subsequence score: every query character must appear in order; earlier,
  // contiguous and word-start matches rank higher.
  function score(name, q) {
    var hay = String(name || "").toLowerCase()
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

  function filter(text) {
    var q = String(text || "").trim().toLowerCase()
    var all = DesktopEntries.applications && DesktopEntries.applications.values ? DesktopEntries.applications.values : []
    var scored = []
    for (var i = 0; i < all.length; i++) {
      var app = all[i]
      if (!app || app.noDisplay) continue
      var rank = launcher.score(app.name, q)
      if (rank >= 0) scored.push({ app: app, rank: rank })
    }
    scored.sort(function(a, b) {
      return b.rank - a.rank || String(a.app.name || "").localeCompare(String(b.app.name || ""))
    })
    launcher.results = scored.slice(0, 60).map(function(entry) { return entry.app })
    launcher.selected = 0
  }

  function move(delta) {
    if (launcher.results.length === 0) return
    launcher.selected = (launcher.selected + delta + launcher.results.length) % launcher.results.length
  }

  function launch(app) {
    if (!app) return
    Quickshell.execDetached(app.command && app.command.length > 0 ? app.command : ["gtk-launch", app.id])
    launcher.visible = false
  }

  function open() {
    input.text = ""
    launcher.filter("")
    launcher.visible = true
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
