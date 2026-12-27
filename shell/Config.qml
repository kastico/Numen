pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// One place for every tunable. shell/tokens.json ships the defaults;
// ~/.config/numen/tokens.json overrides any subset of its keys (deep-merged).
Item {
  id: root

  property var tokens: ({})

  readonly property string userDir: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/numen"
  readonly property string platformDir: Quickshell.env("NUMEN_PLATFORM_DIR") || Quickshell.shellPath("../platform")

  readonly property var bar: root.tokens.bar || ({})
  readonly property var colors: root.tokens.colors || ({})
  readonly property var font: root.tokens.font || ({})
  readonly property var launcher: root.tokens.launcher || ({})
  readonly property var window: root.tokens.window || ({})
  readonly property var motion: root.tokens.motion || ({})
  readonly property var battery: root.tokens.battery || ({})
  readonly property var terminal: root.tokens.terminal || ["ghostty", "-e"]

  readonly property var defaultApps: ({
    "browser": "zen",
    "terminal": "com.mitchellh.ghostty",
    "files": "org.gnome.Nautilus",
    "editor": "org.neovim.nvim"
  })
  property var appsOverrides: ({})
  property var apps: root.defaultApps
  property int desktopRevision: 0

  property var appIconDefaults: ({})
  property var appIconOverrides: ({})
  property var appIcons: ({})

  // Simple Icons ships in shell/fonts; its glyphs are hex codepoints in app-icons.json.
  // Without the font (deleted, or a trimmed install) icons fall back to the bar font.
  readonly property bool appIconFontReady: appIconFont.status === FontLoader.Ready
  readonly property string appIconFamily: appIconFontReady ? appIconFont.name : Config.value(Config.font, "family", "monospace")

  FontLoader {
    id: appIconFont
    source: Qt.resolvedUrl("fonts/SimpleIcons.ttf")
  }

  function value(section, key, fallback) {
    var v = section ? section[key] : undefined
    return v === undefined || v === null ? fallback : v
  }

  function color(name, fallback) {
    return root.colors[name] || fallback
  }

  // Cross-component actions go through Quickshell's IPC so popups and widgets
  // stay independent of each other's object tree.
  function ipc(target, method, args) {
    var cmd = ["qs", "-p", Quickshell.shellPath("."), "ipc", "call", target, method]
    if (args !== undefined) {
      if (Array.isArray(args)) {
        for (var i = 0; i < args.length; i++) cmd.push(String(args[i]))
      } else {
        cmd.push(String(args))
      }
    }
    Quickshell.execDetached(cmd)
  }

  function merge(base, override) {
    if (override === undefined || override === null) return base
    if (base === null || typeof base !== "object" || Array.isArray(override)) return override
    var out = {}
    for (var k in base) out[k] = base[k]
    for (var k in override) out[k] = merge(base[k], override[k])
    return out
  }

  property string defaultsText: ""
  property string overridesText: ""

  function refreshApps() {
    root.apps = root.merge(root.defaultApps, root.appsOverrides || ({}))
  }

  function refreshAppIcons() {
    root.appIcons = root.merge(root.appIconDefaults, root.appIconOverrides)
  }

  // Glyph for a running app, by Wayland appId. Values are hex codepoints from
  // simple-icons.json; the default covers apps with no entry.
  function appIcon(appId) {
    if (!root.appIconFontReady) return "\uf1b2"
    var map = root.appIcons || ({})
    var apps = map.apps || ({})
    var id = String(appId || "")
    var code = apps[id] || apps[id.toLowerCase()] || map.default || "ee26"
    var point = parseInt(code, 16)
    return isNaN(point) ? "" : String.fromCodePoint(point)
  }

  function refresh() {
    try {
      var defaults = JSON.parse(root.defaultsText || "{}")
      var overrides = root.overridesText ? JSON.parse(root.overridesText) : null
      root.tokens = root.merge(defaults, overrides)
    } catch (e) {
      console.warn("Numen: invalid tokens JSON: " + e)
    }
  }

  function appEntry(slot) {
    var revision = root.desktopRevision
    var id = root.apps ? String(root.apps[slot] || "") : ""
    if (!id) return null
    var entry = DesktopEntries.byId(id)
    if (!entry && id.slice(-8) === ".desktop") entry = DesktopEntries.byId(id.slice(0, -8))
    return entry
  }

  function appName(slot) {
    var entry = root.appEntry(slot)
    if (entry && entry.name) return entry.name
    var id = root.apps ? root.apps[slot] : ""
    return id ? String(id).replace(/\.desktop$/, "") : "Not set"
  }

  function cleanCommand(command) {
    var out = []
    if (!command) return out
    for (var i = 0; i < command.length; i++) {
      var arg = String(command[i])
      if (/^%[fFuUdDnNickvm]$/.test(arg)) continue
      out.push(arg)
    }
    return out
  }

  function setApp(slot, id) {
    var next = {}
    for (var k in root.appsOverrides) next[k] = root.appsOverrides[k]
    next[slot] = String(id)
    root.appsOverrides = next
    root.refreshApps()
    Quickshell.execDetached([root.platformDir + "/defaults", "set", String(slot), String(id)])
  }

  function openDefault(slot) {
    var entry = root.appEntry(slot)
    if (entry) {
      var command = root.cleanCommand(entry.command)
      if (entry.runInTerminal) {
        var termEntry = root.appEntry("terminal")
        var termCommand = termEntry ? root.cleanCommand(termEntry.command) : []
        if (termCommand.length === 0) termCommand = ["ghostty"]
        Quickshell.execDetached(termCommand.concat(["-e"]).concat(command.length ? command : ["sh"]))
        return
      }
      if (command.length > 0) {
        Quickshell.execDetached(command)
        return
      }
      Quickshell.execDetached(["gtk-launch", String(entry.id)])
      return
    }
    var id = root.apps ? root.apps[slot] : ""
    if (id) Quickshell.execDetached(["gtk-launch", String(id)])
  }

  FileView {
    path: Quickshell.shellPath("tokens.json")
    watchChanges: true
    onLoaded: {
      root.defaultsText = text()
      root.refresh()
    }
    onFileChanged: reload()
    onLoadFailed: console.warn("Numen: cannot read shell/tokens.json")
  }

  Connections {
    target: DesktopEntries.applications
    function onValuesChanged() { root.desktopRevision++ }
  }

  FileView {
    path: root.userDir + "/apps.json"
    watchChanges: true
    printErrors: false
    onLoaded: {
      try {
        var parsed = JSON.parse(text())
        root.appsOverrides = parsed && typeof parsed === "object" && !Array.isArray(parsed) ? parsed : ({})
      } catch (e) {
        root.appsOverrides = ({})
      }
      root.refreshApps()
    }
    onFileChanged: reload()
    onLoadFailed: {
      root.appsOverrides = ({})
      root.refreshApps()
    }
  }

  FileView {
    path: Quickshell.shellPath("app-icons.json")
    watchChanges: true
    onLoaded: {
      try {
        root.appIconDefaults = JSON.parse(text()) || ({})
      } catch (e) {
        root.appIconDefaults = ({})
      }
      root.refreshAppIcons()
    }
    onFileChanged: reload()
    onLoadFailed: {
      root.appIconDefaults = ({})
      root.refreshAppIcons()
    }
  }

  FileView {
    path: root.userDir + "/app-icons.json"
    watchChanges: true
    printErrors: false
    onLoaded: {
      try {
        root.appIconOverrides = JSON.parse(text()) || ({})
      } catch (e) {
        root.appIconOverrides = ({})
      }
      root.refreshAppIcons()
    }
    onFileChanged: reload()
    onLoadFailed: {
      root.appIconOverrides = ({})
      root.refreshAppIcons()
    }
  }

  FileView {
    path: root.userDir + "/tokens.json"
    watchChanges: true
    printErrors: false
    onLoaded: {
      root.overridesText = text()
      root.refresh()
    }
    onFileChanged: reload()
    onLoadFailed: {
      root.overridesText = ""
      root.refresh()
    }
  }
}
