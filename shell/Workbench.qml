import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "."

// Numen Workbench: the centered command surface. It is organized by intent
// (Cast / Shape / Scry / Tend) instead of a flat list, driven by the action
// registry, and keyboard-first (type to filter, arrows, Enter, Esc, Tab).
PanelWindow {
  id: workbench

  property var ui
  property string group: ""
  property string page: ""
  property real anchorX: -1
  property real anchorY: -1
  property string query: ""
  property string devToolsFilter: ""
  property int selected: 0
  property var registry: ({ groups: [] })
  property var keybindings: []
  property var sandboxes: []
  property string sandboxName: ""

  visible: false
  color: "transparent"
  anchors { top: true; left: true; right: true; bottom: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  readonly property var workbenchTokens: Config.tokens.workbench || ({})
  readonly property int cardWidth: Config.value(workbenchTokens, "width", 780)
  readonly property int sidebarWidth: Config.value(workbenchTokens, "sidebarWidth", 196)
  readonly property int rowHeight: Config.value(workbenchTokens, "rowHeight", 52)
  readonly property int fontSize: Config.value(workbenchTokens, "fontSize", 15)
  readonly property int maxListHeight: Config.value(workbenchTokens, "maxHeight", 540)

  readonly property var groups: {
    var list = workbench.registry && workbench.registry.groups ? workbench.registry.groups : []
    var out = []
    for (var i = 0; i < list.length; i++)
      if (list[i] && !list[i].hidden) out.push(list[i])
    return out
  }

  readonly property var railGroups: [{ id: "", label: "All intents", glyph: "✦", hint: "" }].concat(workbench.groups)

  readonly property var currentGroup: {
    for (var i = 0; i < workbench.groups.length; i++)
      if (workbench.groups[i].id === workbench.group) return workbench.groups[i]
    return workbench.groups.length > 0 ? workbench.groups[0] : ({ id: "cast", label: "Cast", glyph: "󰀻", hint: "", actions: [] })
  }

  readonly property string pageTitle: {
    if (workbench.page === "" && workbench.group === "") return "All intents"
    if (workbench.page === "") return workbench.currentGroup.label || ""
    var meta = settingsMeta(workbench.page)
    if (meta !== null) return meta.title
    if (workbench.page === "sandboxes") return "Sandboxes"
    if (workbench.page === "sandbox") return workbench.sandboxName || "Sandbox"
    if (workbench.page === "defaults") return "Defaults"
    if (workbench.page === "keybindings") return "Keybindings"
    if (workbench.page.indexOf("default-") === 0) return menuCategory(slotForPage(workbench.page)).label
    return workbench.currentGroup.label || ""
  }

  readonly property string pageHint: {
    if (workbench.page === "" && workbench.group === "") return "Type to search every intent"
    if (workbench.page === "") return workbench.currentGroup.hint || ""
    var meta = settingsMeta(workbench.page)
    if (meta !== null) return meta.hint
    if (workbench.page === "sandboxes") return "Pick one, or type a name to create it"
    if (workbench.page === "sandbox") return "Shares, network and live agents"
    if (workbench.page === "defaults") return "Choose which app fills each role"
    if (workbench.page === "keybindings") return "Live Hyprland bindings"
    if (workbench.page.indexOf("default-") === 0) return "Installed apps for " + menuCategory(slotForPage(workbench.page)).label
    return ""
  }

  readonly property var visibleIds: filteredIds()
  readonly property var current: workbench.visibleIds.length > 0
    ? workbench.itemFor(workbench.visibleIds[Math.max(0, Math.min(workbench.selected, workbench.visibleIds.length - 1))])
    : null
  readonly property bool isDetail: workbench.page.indexOf("settings-") === 0
  readonly property var layouts: ["Rail", "Tabs", "Split", "Ledger", "Cards"]
  property string layoutName: Config.value(Config.tokens.workbench || ({}), "layout", "Rail")
  property var listView: null

  onVisibleChanged: {
    if (workbench.visible) {
      workbench.refreshRegistry()
      workbench.refreshKeybindings()
      if (workbench.page === "sandboxes" || workbench.page === "sandbox") workbench.refreshSandboxes()
      Qt.callLater(function() {
        if (workbench.isDetail) settingsDetail.forceActiveFocus()
        else search.forceActiveFocus()
      })
    }
  }

  onUiChanged: if (workbench.ui) workbench.ui.workbench = workbench

  onPageChanged: {
    workbench.selected = 0
    workbench.query = ""
    if (search.text !== "") search.text = ""
    if (workbench.listView) workbench.listView.contentY = 0
    if (workbench.page === "sandboxes" || workbench.page === "sandbox") workbench.refreshSandboxes()
    if (workbench.visible) Qt.callLater(function() {
      if (workbench.isDetail) settingsDetail.forceActiveFocus()
      else search.forceActiveFocus()
    })
  }

  Component.onCompleted: {
    if (workbench.ui) workbench.ui.workbench = workbench
    workbench.refreshRegistry()
    workbench.refreshKeybindings()
  }

  Component.onDestruction: if (workbench.ui && workbench.ui.workbench === workbench) workbench.ui.workbench = null

  function toggleFromBar(x, y) {
    if (workbench.visible) {
      workbench.visible = false
      return
    }
    workbench.reset()
    workbench.anchorX = x === undefined || x === null ? -1 : x
    workbench.anchorY = y === undefined || y === null ? -1 : y
    workbench.visible = true
  }

  function settingsMeta(pageName) {
    switch (pageName) {
    case "settings-bar": return { title: "Bar", hint: "Height, padding, spacing and chip radius" }
    case "settings-extensions": return { title: "Extensions", hint: "Widgets and extensions placed on the bar" }
    case "settings-menus": return { title: "Menus", hint: "Workbench and Launcher size, rows and fonts" }
    case "settings-numen": return { title: "Numen", hint: "Colors, typography, borders, padding and chamfer" }
    case "settings-workspaces": return { title: "Workspaces", hint: "Open apps in every workspace" }
    case "settings-fonts": return { title: "Typefaces", hint: "Every font installed on this desktop" }
    case "settings-devtools": return { title: "Dev Tools", hint: "Install or remove development tools" }
    case "settings-files": return { title: "Config Files", hint: "Open Numen, action and Hyprland config files" }
    default: return null
    }
  }

  function activeGroup() { return workbench.group }

  function menuCategory(slot) {
    switch (slot) {
    case "browser": return { id: "cat:browser", label: "Default Browser", href: "Browser", hint: "App that opens links and web pages", icon: "󰖟", slot: "browser" }
    case "terminal": return { id: "cat:terminal", label: "Default Terminal", href: "Terminal", hint: "App used for terminal shortcuts", icon: "󰆍", slot: "terminal" }
    case "files": return { id: "cat:files", label: "Default Files", href: "Files", hint: "App that opens folders and files", icon: "󰉋", slot: "files" }
    case "editor": return { id: "cat:editor", label: "Default Editor", href: "Editor", hint: "App that opens text files", icon: "󰏫", slot: "editor" }
    default: return { id: "", label: "", icon: "", slot: "" }
    }
  }

  function slotForPage(name) {
    if (name.indexOf("default-") === 0) return name.slice(8)
    return ""
  }

  function refreshRegistry() {
    if (!actionProc.running) actionProc.running = true
  }

  function refreshKeybindings() {
    if (!bindProc.running) bindProc.running = true
  }

  function findAction(id) {
    var list = workbench.registry && workbench.registry.groups ? workbench.registry.groups : []
    for (var i = 0; i < list.length; i++) {
      var actions = list[i] && list[i].actions ? list[i].actions : []
      for (var j = 0; j < actions.length; j++)
        if (actions[j] && actions[j].id === id) return actions[j]
    }
    return null
  }

  function refreshSandboxes() {
    if (!sandboxProc.running) sandboxProc.running = true
  }

  function runSandbox(args) {
    if (sandboxExec.running) return
    sandboxExec.command = [Config.platformDir + "/sandbox"].concat(args)
    sandboxExec.running = true
  }

  function sandboxByName(name) {
    for (var i = 0; i < workbench.sandboxes.length; i++)
      if (workbench.sandboxes[i] && workbench.sandboxes[i].name === name) return workbench.sandboxes[i]
    return null
  }

  // Agent sessions whose cwd is inside the sandbox home or work.
  function agentsIn(sandbox) {
    if (!sandbox) return []
    var list = Services.agents || []
    var roots = [String(sandbox.home || ""), String(sandbox.work || "")]
    var out = []
    for (var i = 0; i < list.length; i++) {
      var agent = list[i]
      if (!agent) continue
      if (String(agent.sandbox || "") === String(sandbox.name || "")) {
        out.push(agent)
        continue
      }
      var cwd = String(agent.cwd || "")
      for (var r = 0; r < roots.length; r++) {
        var root = roots[r].replace(/\/$/, "")
        if (root !== "" && (cwd === root || cwd.indexOf(root + "/") === 0)) {
          out.push(agent)
          break
        }
      }
    }
    return out
  }

  function clockText(seconds) {
    var total = Math.max(0, Math.floor(Number(seconds) || 0))
    var minutes = Math.floor(total / 60)
    if (minutes < 60) return minutes + "m"
    return Math.floor(minutes / 60) + "h " + (minutes % 60) + "m"
  }

  function modText(mask) {
    var parts = []
    if (mask & 64) parts.push("SUPER")
    if (mask & 4) parts.push("CTRL")
    if (mask & 8) parts.push("ALT")
    if (mask & 1) parts.push("SHIFT")
    if (mask & 2) parts.push("CAPS")
    if (mask & 16) parts.push("MOD2")
    if (mask & 32) parts.push("MOD3")
    if (mask & 128) parts.push("MOD5")
    return parts.join(" + ")
  }

  function keyText(bind) {
    var key = String(bind.key || "").trim()
    if (key !== "") return key
    var code = Number(bind.keycode || 0)
    var digits = { 10: "1", 11: "2", 12: "3", 13: "4", 14: "5", 15: "6", 16: "7", 17: "8", 18: "9", 19: "0" }
    if (digits[code]) return digits[code]
    if (code > 0) return "code:" + code
    return ""
  }

  function parseBindings(raw) {
    var out = []
    try {
      var data = JSON.parse(raw || "[]")
      for (var i = 0; i < data.length; i++) {
        var bind = data[i]
        var key = workbench.keyText(bind)
        var mods = workbench.modText(Number(bind.modmask || 0))
        if (key === "" && mods === "") continue
        var shortcut = mods !== "" && key !== "" ? mods + " + " + key : (key || mods)
        out.push({
          description: String(bind.description || "").trim(),
          shortcut: shortcut
        })
      }
    } catch (e) {
      out = []
    }
    return out
  }

  function categoryText(app) {
    var cats = app ? app.categories : null
    if (!cats) return ""
    if (typeof cats === "string") return cats.toLowerCase()
    var out = ""
    for (var i = 0; i < cats.length; i++) out += String(cats[i]).toLowerCase() + " "
    return out
  }

  function matchesSlot(slot, app) {
    var cats = categoryText(app)
    var hay = (String(app.name || "") + " " + String(app.id || "")).toLowerCase()
    if (slot === "browser")
      return cats.indexOf("webbrowser") >= 0 || /firefox|zen|chrom|brave|mullvad|vivaldi|edge|browser/.test(hay)
    if (slot === "terminal")
      return cats.indexOf("terminalemulator") >= 0 || /ghostty|kitty|alacritty|foot|wezterm|konsole|xterm/.test(hay)
    if (slot === "files")
      return cats.indexOf("filemanager") >= 0 || /nautilus|dolphin|thunar|nemo|pcman/.test(hay)
    if (slot === "editor")
      return cats.indexOf("texteditor") >= 0 || /neovim|nvim|vim|helix|code|zed|kate|emacs|gedit|sublime/.test(hay)
    return false
  }

  function appList(slot) {
    var all = DesktopEntries.applications && DesktopEntries.applications.values ? DesktopEntries.applications.values : []
    var out = []
    var seen = ({})
    for (var i = 0; i < all.length; i++) {
      var app = all[i]
      if (!app || app.noDisplay) continue
      var id = String(app.id || "")
      var name = String(app.name || "")
      if (id.indexOf("open") >= 0 || name.toLowerCase().indexOf("url launcher") >= 0) continue
      if (!matchesSlot(slot, app)) continue
      if (seen[id]) continue
      seen[id] = true
      out.push(app)
    }
    var currentId = Config.apps ? String(Config.apps[slot] || "") : ""
    if (currentId !== "" && !seen[currentId]) {
      var currentApp = DesktopEntries.byId(currentId)
      if (currentApp) out.push(currentApp)
    }
    out.sort(function(a, b) { return String(a.name || a.id).localeCompare(String(b.name || b.id)) })
    return out
  }

  function idsForView() {
    if (workbench.page === "") {
      // Typing searches every intent, not just the highlighted one.
      if (workbench.query.trim() !== "") {
        var every = []
        for (var g = 0; g < workbench.groups.length; g++) {
          var groupActions = workbench.groups[g].actions || []
          for (var a = 0; a < groupActions.length; a++)
            if (groupActions[a] && groupActions[a].id) every.push("action:" + groupActions[a].id)
        }
        return every
      }
      // Hub: every intent with its first actions, so nothing hides behind the rail.
      if (workbench.group === "") {
        var hub = []
        for (var h = 0; h < workbench.groups.length; h++) {
          var hubGroup = workbench.groups[h]
          hub.push("group:" + hubGroup.id)
          var top = hubGroup.actions || []
          for (var t = 0; t < Math.min(3, top.length); t++)
            if (top[t] && top[t].id) hub.push("action:" + top[t].id)
        }
        return hub
      }
      var actions = workbench.currentGroup && workbench.currentGroup.actions ? workbench.currentGroup.actions : []
      var out = []
      for (var i = 0; i < actions.length; i++)
        if (actions[i] && actions[i].id) out.push("action:" + actions[i].id)
      return out
    }

    if (workbench.page === "defaults")
      return ["cat:browser", "cat:terminal", "cat:files", "cat:editor", "back"]

    var slot = slotForPage(workbench.page)
    if (slot !== "") {
      var apps = appList(slot)
      var ids = []
      for (var j = 0; j < apps.length; j++) ids.push("choice:" + apps[j].id)
      ids.push("back")
      return ids
    }

    if (workbench.page === "keybindings") {
      var bindIds = []
      for (var k = 0; k < workbench.keybindings.length; k++) bindIds.push("bind:" + k)
      bindIds.push("back")
      return bindIds
    }

    if (workbench.page === "sandboxes") {
      var sandboxIds = []
      if (workbench.query.trim() !== "") sandboxIds.push("sandbox:new")
      for (var s = 0; s < workbench.sandboxes.length; s++) sandboxIds.push("sandbox:" + workbench.sandboxes[s].name)
      sandboxIds.push("back")
      return sandboxIds
    }

    if (workbench.page === "sandbox") {
      var detailIds = []
      var current = workbench.sandboxByName(workbench.sandboxName)
      if (current) {
        detailIds.push("sb:enter")
        detailIds.push("sb:net")
        detailIds.push("sb:access")
        detailIds.push("sb:writable")
        detailIds.push("sb:readonly")
        detailIds.push("sb:hidden")
        var installed = current.installed || []
        for (var inst = 0; inst < installed.length; inst++) detailIds.push("sb:installed:" + inst)
        var shares = current.shares || []
        for (var d = 0; d < shares.length; d++) detailIds.push("sb:share:" + d)
        var runs = current.running || []
        for (var run = 0; run < runs.length; run++) detailIds.push("sb:run:" + run)
        var agents = workbench.agentsIn(current)
        for (var ag = 0; ag < agents.length; ag++) detailIds.push("sb:agent:" + ag)
        if (workbench.query.trim() !== "") detailIds.push("sb:share-new")
      }
      detailIds.push("back")
      return detailIds
    }

    return []
  }

  function itemFor(id) {
    if (id === "back") return { label: "Back", icon: "󰁍", back: true }

    if (id.indexOf("group:") === 0) {
      var groupId = id.slice(6)
      for (var gi = 0; gi < workbench.groups.length; gi++) {
        var group = workbench.groups[gi]
        if (group.id === groupId)
          return { label: group.label || groupId, hint: group.hint || "", icon: group.glyph || "", group: true, groupId: groupId }
      }
      return null
    }

    if (id.indexOf("action:") === 0) {
      var action = findAction(id.slice(7))
      if (!action) return null
      return {
        label: action.label || action.id,
        hint: action.hint || "",
        icon: action.glyph || "",
        action: action,
        value: action.value !== undefined ? String(action.value) : undefined
      }
    }

    if (id.indexOf("cat:") === 0) {
      var info = menuCategory(id.slice(4))
      return {
        label: info.label,
        hint: info.hint,
        icon: info.icon,
        category: info.slot,
        value: Config.appName(info.slot)
      }
    }

    if (id.indexOf("choice:") === 0) {
      var appId = id.slice(7)
      var slot = slotForPage(workbench.page)
      var app = DesktopEntries.byId(appId)
      if (!app) return { label: appId, icon: "󰀻", choice: { slot: slot, id: appId } }
      return {
        label: app.name || appId,
        image: Quickshell.iconPath(app.icon, "application-x-executable"),
        selected: Config.apps && Config.apps[slot] === appId,
        choice: { slot: slot, id: appId }
      }
    }

    if (id.indexOf("bind:") === 0) {
      var bind = workbench.keybindings[parseInt(id.slice(5), 10)]
      if (!bind) return null
      return {
        label: bind.description !== "" ? bind.description : bind.shortcut,
        value: bind.description !== "" ? bind.shortcut : "",
        icon: "󰌌",
        valueWidth: 170,
        binding: true
      }
    }

    if (id.indexOf("sandbox:") === 0) {
      var sandboxId = id.slice(8)
      if (sandboxId === "new") {
        var wantedName = workbench.query.trim()
        return {
          label: "Create sandbox \"" + wantedName + "\"",
          hint: "Fresh home and work, then open a terminal",
          icon: "＋",
          sandboxNew: wantedName
        }
      }
      var sandbox = workbench.sandboxByName(sandboxId)
      if (!sandbox) return null
      var live = workbench.agentsIn(sandbox)
      var state = sandbox.running && sandbox.running.length > 0 ? "running" : (sandbox.offline ? "offline" : "online")
      var extra = []
      var shareCount = (sandbox.shares || []).length
      if (shareCount > 0) extra.push(shareCount + (shareCount === 1 ? " share" : " shares"))
      var toolCount = 0
      var toolGroups = sandbox.installed || []
      for (var tg = 0; tg < toolGroups.length; tg++) toolCount += (toolGroups[tg].items || []).length
      if (toolCount > 0) extra.push(toolCount + (toolCount === 1 ? " tool" : " tools"))
      if (live.length > 0) extra.push(live.length + (live.length === 1 ? " agent" : " agents"))
      return {
        label: sandbox.name,
        value: state,
        icon: "󰒃",
        hint: String(sandbox.work || "") + (extra.length > 0 ? "  ·  " + extra.join(" · ") : ""),
        sandbox: sandbox
      }
    }

    if (id === "sb:enter")
      return { label: "Enter sandbox", hint: "Open a terminal inside " + workbench.sandboxName, icon: "▶", sandboxEnter: true }

    if (id === "sb:net") {
      var netSandbox = workbench.sandboxByName(workbench.sandboxName)
      var netOff = netSandbox && netSandbox.offline
      return {
        label: "Network",
        value: netOff ? "off" : "on",
        hint: "Enter to turn it " + (netOff ? "on" : "off"),
        icon: "󰖟",
        sandboxNetwork: true
      }
    }

    if (id === "sb:access") {
      var accessSandbox = workbench.sandboxByName(workbench.sandboxName)
      var access = accessSandbox ? accessSandbox.permissions : null
      if (!access) return null
      return {
        label: "Access",
        value: "uid " + access.uid,
        hint: String(access.user || "") + " · no capabilities · not root",
        icon: "󰌾",
        sandboxInfo: true
      }
    }

    if (id === "sb:writable" || id === "sb:readonly") {
      var permSandbox = workbench.sandboxByName(workbench.sandboxName)
      var perms = permSandbox ? permSandbox.permissions : null
      if (!perms) return null
      var paths = id === "sb:writable" ? (perms.writable || []) : (perms.readonly || [])
      return {
        label: id === "sb:writable" ? "Writable" : "Read-only",
        value: String(paths.length),
        hint: paths.join(", "),
        icon: id === "sb:writable" ? "󰏫" : "󰈈",
        sandboxInfo: true
      }
    }

    if (id === "sb:hidden") {
      var hiddenSandbox = workbench.sandboxByName(workbench.sandboxName)
      var hidden = hiddenSandbox && hiddenSandbox.permissions ? (hiddenSandbox.permissions.hidden || []) : []
      return {
        label: "Host",
        value: "hidden",
        hint: "home replaced · " + hidden.join(", ") + " hidden",
        icon: "󰒃",
        sandboxInfo: true
      }
    }

    if (id.indexOf("sb:installed:") === 0) {
      var toolSandbox = workbench.sandboxByName(workbench.sandboxName)
      var group = toolSandbox ? (toolSandbox.installed || [])[parseInt(id.slice(13), 10)] : null
      if (!group) return null
      return {
        label: "Installed · " + String(group.kind || ""),
        value: String((group.items || []).length),
        hint: (group.items || []).join(", "),
        icon: "󰏗",
        sandboxInfo: true
      }
    }

    if (id.indexOf("sb:share:") === 0) {
      var shareSandbox = workbench.sandboxByName(workbench.sandboxName)
      var share = shareSandbox ? (shareSandbox.shares || [])[parseInt(id.slice(9), 10)] : null
      if (!share) return null
      return {
        label: "Share " + share.dest,
        value: share.mode,
        hint: share.path + "  ·  Enter to unshare",
        icon: "󰉋",
        sandboxShare: share
      }
    }

    if (id.indexOf("sb:run:") === 0) {
      var runSandbox = workbench.sandboxByName(workbench.sandboxName)
      var runInfo = runSandbox ? (runSandbox.running || [])[parseInt(id.slice(7), 10)] : null
      if (!runInfo) return null
      return { label: "Running", value: workbench.clockText(runInfo.elapsed), hint: "pid " + runInfo.pid, icon: "▶", sandboxInfo: true }
    }

    if (id.indexOf("sb:agent:") === 0) {
      var agentSandbox = workbench.sandboxByName(workbench.sandboxName)
      var agent = workbench.agentsIn(agentSandbox)[parseInt(id.slice(9), 10)]
      if (!agent) return null
      return {
        label: String(agent.name || agent.id || "agent") + " · " + String(agent.status || ""),
        value: workbench.clockText(agent.elapsed),
        hint: String(agent.action || agent.title || "") + (agent.project ? "  ·  " + agent.project : ""),
        icon: "󰚩",
        sandboxInfo: true
      }
    }

    if (id === "sb:share-new") {
      var shareTarget = workbench.query.trim()
      return { label: "Share " + shareTarget, hint: "Mount it read-only in this sandbox", icon: "＋", sandboxNewShare: shareTarget }
    }

    return null
  }

  function filteredIds() {
    var ids = idsForView()
    var q = workbench.query.trim().toLowerCase()
    if (q === "") return ids
    var out = []
    for (var i = 0; i < ids.length; i++) {
      var id = ids[i]
      if (id === "back") continue
      var entry = workbench.itemFor(id)
      if (!entry) continue
      var hay = (String(entry.label || "") + " " + String(entry.value || "") + " " + String(entry.hint || "")).toLowerCase()
      if (hay.indexOf(q) >= 0) out.push(id)
    }
    return out
  }

  function clampSelection() {
    var count = workbench.visibleIds.length
    workbench.selected = count > 0 ? Math.max(0, Math.min(workbench.selected, count - 1)) : 0
  }

  function moveSelection(delta) {
    var count = workbench.visibleIds.length
    if (count === 0) return
    workbench.selected = (workbench.selected + delta + count) % count
    ensureSelectedVisible()
  }

  function ensureSelectedVisible() {
    var flick = workbench.listView
    if (!flick) return
    var y = workbench.selected * workbench.rowHeight
    if (y < flick.contentY) flick.contentY = y
    else if (y + workbench.rowHeight > flick.contentY + flick.height)
      flick.contentY = Math.min(flick.contentHeight - flick.height, y + workbench.rowHeight - flick.height)
  }

  function activateSelected() {
    if (workbench.visibleIds.length > 0) workbench.activate(workbench.visibleIds[workbench.selected])
  }

  function nextGroup(delta) {
    var list = workbench.groups
    if (list.length === 0) return
    var index = workbench.group === "" ? -1 : 0
    for (var i = 0; i < list.length; i++)
      if (list[i].id === workbench.group) index = i
    index = (index + delta + list.length) % list.length
    workbench.setGroup(list[index].id)
  }

  function setLayout(name) {
    var wanted = String(name || "").toLowerCase()
    for (var i = 0; i < workbench.layouts.length; i++)
      if (workbench.layouts[i].toLowerCase() === wanted) workbench.layoutName = workbench.layouts[i]
  }

  function stepLayout(delta) {
    var index = workbench.layouts.indexOf(workbench.layoutName)
    var count = workbench.layouts.length
    workbench.layoutName = workbench.layouts[(index + delta + count) % count]
  }

  function setGroup(id) {
    workbench.group = id
    workbench.page = ""
    workbench.query = ""
    workbench.devToolsFilter = ""
    workbench.selected = 0
    if (search.text !== "") search.text = ""
    if (workbench.listView) workbench.listView.contentY = 0
  }

  function goBack() {
    if (workbench.page === "sandbox") {
      workbench.page = "sandboxes"
      workbench.query = ""
      workbench.selected = 0
      if (search.text !== "") search.text = ""
      return
    }
    if (workbench.page.indexOf("default-") === 0) {
      workbench.page = "defaults"
      workbench.query = ""
      workbench.selected = 0
      return
    }
    if (workbench.page !== "") {
      workbench.page = ""
      workbench.query = ""
      workbench.devToolsFilter = ""
      workbench.selected = 0
      return
    }
    workbench.visible = false
  }

  function activate(id) {
    var entry = itemFor(id)
    if (!entry) return

    if (entry.back) {
      workbench.goBack()
      return
    }
    if (entry.group) {
      workbench.setGroup(entry.groupId)
      return
    }
    if (entry.binding) return

    if (entry.sandbox) {
      workbench.sandboxName = entry.sandbox.name
      workbench.page = "sandbox"
      workbench.query = ""
      workbench.selected = 0
      if (search.text !== "") search.text = ""
      return
    }

    if (entry.sandboxNew) {
      workbench.visible = false
      Quickshell.execDetached([Config.platformDir + "/sandbox", "open", entry.sandboxNew])
      return
    }

    if (entry.sandboxEnter) {
      workbench.visible = false
      Quickshell.execDetached([Config.platformDir + "/sandbox", "open", workbench.sandboxName])
      return
    }

    if (entry.sandboxNetwork) {
      var netTarget = workbench.sandboxByName(workbench.sandboxName)
      if (netTarget) workbench.runSandbox(["network", workbench.sandboxName, netTarget.offline ? "on" : "off"])
      return
    }

    if (entry.sandboxShare) {
      workbench.runSandbox(["unshare", workbench.sandboxName, entry.sandboxShare.dest])
      return
    }

    if (entry.sandboxNewShare) {
      workbench.runSandbox(["share", workbench.sandboxName, entry.sandboxNewShare])
      workbench.query = ""
      if (search.text !== "") search.text = ""
      return
    }

    if (entry.sandboxInfo) return

    if (entry.action) {
      var action = entry.action
      if (action.view) {
        workbench.page = action.view
        workbench.devToolsFilter = String(action.filter || "")
        workbench.query = ""
        workbench.selected = 0
        if (search.text !== "") search.text = ""
        return
      }
      workbench.visible = false
      Quickshell.execDetached([Config.platformDir + "/action", "run", action.id])
      return
    }

    if (entry.category) {
      workbench.page = "default-" + entry.category
      workbench.query = ""
      workbench.selected = 0
      if (search.text !== "") search.text = ""
      return
    }

    if (entry.choice) {
      Config.setApp(entry.choice.slot, entry.choice.id)
      workbench.page = "defaults"
      workbench.query = ""
      workbench.selected = 0
      if (search.text !== "") search.text = ""
      return
    }
  }

  Process {
    id: actionProc
    command: [Config.platformDir + "/action", "list"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          var parsed = JSON.parse(text)
          if (parsed && parsed.groups) workbench.registry = parsed
        } catch (e) {
          console.warn("Numen Workbench: invalid action registry")
        }
      }
    }
  }

  Process {
    id: bindProc
    command: ["hyprctl", "binds", "-j"]
    stdout: StdioCollector {
      onStreamFinished: workbench.keybindings = workbench.parseBindings(text)
    }
  }

  Process {
    id: sandboxProc
    command: [Config.platformDir + "/sandbox", "list", "--json"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          var data = JSON.parse(text)
          workbench.sandboxes = data && Array.isArray(data.sandboxes) ? data.sandboxes : []
          workbench.clampSelection()
        } catch (e) {
          console.warn("Numen Workbench: invalid sandbox list")
        }
      }
    }
  }

  Process {
    id: sandboxExec
    onExited: workbench.refreshSandboxes()
  }

  IpcHandler {
    target: "workbench"

    function toggle(): void {
      if (workbench.visible) {
        workbench.visible = false
        return
      }
      workbench.reset()
      workbench.visible = true
    }

    function open(): void {
      workbench.reset()
      workbench.visible = true
    }

    function openPower(): void {
      workbench.reset()
      workbench.group = "tend"
      workbench.visible = true
    }

    function openDefaults(): void {
      workbench.reset()
      workbench.group = "shape"
      workbench.page = "defaults"
      workbench.visible = true
    }

    function openSandboxes(): void {
      workbench.reset()
      workbench.group = "ai"
      workbench.page = "sandboxes"
      workbench.visible = true
      workbench.refreshSandboxes()
    }

    function openDefaultsSlot(slot: string): void {
      if (slot !== "browser" && slot !== "terminal" && slot !== "files" && slot !== "editor") return
      workbench.reset()
      workbench.group = "shape"
      workbench.page = "default-" + slot
      workbench.visible = true
    }

    function openKeybindings(): void {
      workbench.reset()
      workbench.group = "shape"
      workbench.page = "keybindings"
      workbench.visible = true
      workbench.refreshKeybindings()
    }

    function openSettings(): void {
      workbench.reset()
      workbench.group = "settings"
      workbench.visible = true
    }

    function openSettingsSection(section: string, filter: string): void {
      if (section !== "bar" && section !== "extensions" && section !== "menus" && section !== "numen" && section !== "workspaces" && section !== "devtools" && section !== "files" && section !== "fonts") return
      workbench.reset()
      workbench.group = section === "devtools" ? "forge" : "settings"
      workbench.devToolsFilter = filter || ""
      workbench.page = "settings-" + section
      workbench.visible = true
    }

    function layout(name: string): void { workbench.setLayout(name) }
    function nextLayout(): void { workbench.stepLayout(1) }
    function setDefault(slot: string, id: string): void {
      if (slot !== "browser" && slot !== "terminal" && slot !== "files" && slot !== "editor") return
      Config.setApp(slot, id)
    }

    function close(): void {
      workbench.visible = false
    }
  }

  function reset() {
    workbench.group = ""
    workbench.anchorX = -1
    workbench.anchorY = -1
    workbench.page = ""
    workbench.query = ""
    workbench.devToolsFilter = ""
    workbench.selected = 0
    if (search.text !== "") search.text = ""
    if (workbench.listView) workbench.listView.contentY = 0
  }

  MouseArea {
    anchors.fill: parent
    onClicked: workbench.visible = false
  }

  // Invisible, but it owns every keystroke. The layouts only draw the query.
  TextInput {
    id: search
    width: 1
    height: 1
    opacity: 0
    onTextChanged: {
      workbench.query = text
      workbench.selected = 0
      if (workbench.listView) workbench.listView.contentY = 0
    }
    Keys.onPressed: function(event) {
      if (event.key === Qt.Key_Escape) {
        workbench.goBack()
        event.accepted = true
      } else if (event.key === Qt.Key_Down) {
        workbench.moveSelection(1)
        event.accepted = true
      } else if (event.key === Qt.Key_Up) {
        workbench.moveSelection(-1)
        event.accepted = true
      } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
        workbench.activateSelected()
        event.accepted = true
      } else if (event.key === Qt.Key_Tab && (event.modifiers & Qt.ControlModifier)) {
        workbench.stepLayout((event.modifiers & Qt.ShiftModifier) ? -1 : 1)
        event.accepted = true
      } else if (event.key === Qt.Key_Tab) {
        workbench.nextGroup((event.modifiers & Qt.ShiftModifier) ? -1 : 1)
        event.accepted = true
      } else if ((event.modifiers & Qt.ControlModifier) && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
        var idx = event.key - Qt.Key_1
        if (idx < workbench.groups.length) workbench.setGroup(workbench.groups[idx].id)
        event.accepted = true
      }
    }
  }

  PopupCard {
    id: card
    x: workbench.anchorY >= 0
      ? Math.max(8, Math.min(parent.width - width - 8, workbench.anchorX - width / 2))
      : (parent.width - width) / 2
    y: workbench.anchorY >= 0
      ? Math.min(parent.height - height - 8, workbench.anchorY + 6)
      : (parent.height - height) / 2
    width: body.item && body.item.preferredWidth ? body.item.preferredWidth : workbench.cardWidth
    height: content.implicitHeight + card.contentPadding * 2

    Column {
      id: content
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.topMargin: card.contentPadding
      anchors.leftMargin: card.contentPadding
      anchors.rightMargin: card.contentPadding

      Loader {
        id: body
        width: parent.width
        height: item ? item.implicitHeight : 0
        visible: !workbench.isDetail
        source: "workbench/" + workbench.layoutName + ".qml"
        onLoaded: if (item) item.host = workbench
      }

      SettingsDetail {
        id: settingsDetail
        width: parent.width
        visible: workbench.isDetail
        workbench: workbench
      }
    }
  }
}
