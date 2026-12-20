pragma Singleton
import QtQuick
import Quickshell

// Small helpers legacy panels expect from the host. These are Numen's own
// implementations; nothing is imported from another shell.
QtObject {
  id: root

  property var execCalls: []

  function alpha(c, a) {
    if (c === undefined || c === null) return "transparent"
    var r = 1, g = 1, b = 1
    if (typeof c === "string") {
      var s = String(c).trim()
      if (s === "transparent") return "transparent"
      if (s.charAt(0) === "#") {
        if (s.length === 7) {
          r = parseInt(s.slice(1, 3), 16) / 255
          g = parseInt(s.slice(3, 5), 16) / 255
          b = parseInt(s.slice(5, 7), 16) / 255
        } else if (s.length === 9) {
          r = parseInt(s.slice(3, 5), 16) / 255
          g = parseInt(s.slice(5, 7), 16) / 255
          b = parseInt(s.slice(7, 9), 16) / 255
        }
      }
    } else {
      r = c.r !== undefined ? c.r : 1
      g = c.g !== undefined ? c.g : 1
      b = c.b !== undefined ? c.b : 1
    }
    return Qt.rgba(r, g, b, Math.max(0, Math.min(1, Number(a) || 0)))
  }

  function clamp(value, min, max) {
    return Math.max(min, Math.min(max, Number(value)))
  }

  function shellQuote(value) {
    return "'" + String(value).replace(/'/g, "'\\''") + "'"
  }

  function execArgv(argv) {
    var args = Array.isArray(argv) ? argv.map(String) : [String(argv)]
    root.execCalls = root.execCalls.concat([args])
    if (args.length > 0) Quickshell.execDetached(args)
  }

  function notify(title, body) {
    var text = String(title === undefined ? "" : title)
    var args = ["notify-send", "Numen"]
    if (body !== undefined && String(body) !== "") args.push(text + " — " + String(body))
    else args.push(text)
    Quickshell.execDetached(args)
  }

  function wheelSteps(accumulator, angle, step) {
    var a = Number(angle) || 0
    var s = Number(step) || 120
    if (a === 0) return 0
    return a > 0 ? 1 : -1
  }

  function reset() { root.execCalls = [] }
}
