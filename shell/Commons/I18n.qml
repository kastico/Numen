pragma Singleton
import QtQuick

QtObject {
  id: root
  property string language: "en"
  property bool rightToLeft: false
  property string formatLocale: "en_US"

  function humanize(key) {
    var s = String(key || "")
    var parts = s.split(".")
    var leaf = parts.length ? parts[parts.length - 1] : s
    leaf = leaf.replace(/[_-]+/g, " ").replace(/([a-z0-9])([A-Z])/g, "$1 $2").replace(/\s+/g, " ").trim()
    if (!leaf) return s
    return leaf.charAt(0).toUpperCase() + leaf.slice(1)
  }

  function t(key, ...args) {
    var out = root.humanize(key)
    if (args.length) {
      // Keep the familiar QML `.arg()` chain available on returned strings.
      for (var i = 0; i < args.length; i++) out = out.arg(args[i])
    }
    return out
  }

  function tn(key, count) {
    return root.t(key)
  }

  function formatNumber(value, decimals) {
    var n = Number(value)
    if (!isFinite(n)) return String(value === undefined ? "" : value)
    var d = decimals === undefined ? 0 : Number(decimals)
    return n.toLocaleString(Qt.locale(root.formatLocale), "f", d)
  }
}
