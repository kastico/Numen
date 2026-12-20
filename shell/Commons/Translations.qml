import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

QtObject {
  id: root
  property string directory: ""
  property var catalog: ({})
  property string language: I18n.language
  readonly property bool rightToLeft: I18n.rightToLeft

  function reload() { file.reload() }

  function t(key, fallback) {
    var v = catalog && catalog[key] !== undefined ? catalog[key] : undefined
    if (v === undefined || v === null) return fallback !== undefined ? String(fallback) : I18n.t(key)
    return String(v)
  }
  function tn(key, count) { return t(key) }
  function formatNumber(value, decimals) { return I18n.formatNumber(value, decimals) }

  property FileView file: FileView {
    id: file
    path: {
      var dir = String(root.directory || "")
      if (!dir) return ""
      dir = dir.replace(/^file:\/\//, "")
      try { dir = decodeURIComponent(dir) } catch (e) {}
      return dir + "/" + (root.language || "en") + ".json"
    }
    blockLoading: true
    printErrors: false
    onLoaded: {
      try {
        var data = JSON.parse(text())
        root.catalog = data && typeof data === "object" ? data : ({})
      } catch (e) {
        root.catalog = ({})
      }
    }
    onLoadFailed: root.catalog = ({})
  }
}
