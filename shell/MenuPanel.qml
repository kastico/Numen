import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "."

// Centered command menu opened from the Numen sigil.
PanelWindow {
  id: menu

  property var ui
  property var stack: ["root"]
  property var keybindings: []

  visible: false
  color: "transparent"
  anchors { top: true; left: true; right: true; bottom: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  readonly property int cardWidth: Config.value(Config.tokens.menu, "width", 360)
  readonly property int rowHeight: Config.value(Config.tokens.menu, "rowHeight", 42)
  readonly property int fontSize: Config.value(Config.tokens.menu, "fontSize", 15)
  readonly property string activeMenu: stack[stack.length - 1]
  readonly property bool wideMenu: menu.activeMenu === "keybindings"
  readonly property int maxListHeight: Math.max(240, Math.min(680, menu.height - 160))

  readonly property var items: ({
    "applications": { label: "Applications", icon: "󰀻", action: "launcher" },
    "browser": { label: "Browser", icon: "󰖟", action: "browser" },
    "terminal": { label: "Terminal", icon: "󰆍", action: "terminal" },
    "files": { label: "Files", icon: "󰉋", action: "files" },
    "editor": { label: "Editor", icon: "󰏫", action: "editor" },
    "defaults": { label: "Defaults", icon: "󰒓", submenu: ["default-browser", "default-terminal", "default-files", "default-editor"] },
    "keybindings": { label: "Keybindings", icon: "󰌌", submenu: [] },
    "system": { label: "System", icon: "󰒲", submenu: ["display", "sound", "network", "bluetooth", "notifications", "monitor", "ai"] },
    "power": { label: "Power", icon: "󰐥", submenu: ["lock", "logout", "reboot", "shutdown"] },

    "default-browser": { label: "Browser", icon: "󰖟", category: "default-browser", slot: "browser" },
    "default-terminal": { label: "Terminal", icon: "󰆍", category: "default-terminal", slot: "terminal" },
    "default-files": { label: "Files", icon: "󰉋", category: "default-files", slot: "files" },
    "default-editor": { label: "Editor", icon: "󰏫", category: "default-editor", slot: "editor" },

    "display": { label: "Display", icon: "󰍹", popup: "display" },
    "sound": { label: "Sound", icon: "󰕾", popup: "audio" },
    "network": { label: "Network", icon: "󰖟", popup: "network" },
    "bluetooth": { label: "Bluetooth", icon: "󰂯", popup: "bluetooth" },
    "notifications": { label: "Notifications", icon: "󰂚", popup: "notifications" },
    "monitor": { label: "System monitor", icon: "󰍛", popup: "system" },
    "ai": { label: "AI usage", icon: "󰚩", popup: "ai" },

    "lock": { label: "Lock", icon: "󰌾", action: "lock" },
    "logout": { label: "Log Out", icon: "󰈆", action: "logout" },
    "reboot": { label: "Reboot", icon: "󰜉", action: "reboot" },
    "shutdown": { label: "Shut Down", icon: "󰐥", action: "shutdown" },
    "back": { label: "Back", icon: "󰁍", action: "back" }
  })

  onVisibleChanged: {
    if (menu.visible) menu.refreshKeybindings()
  }

  onActiveMenuChanged: flick.contentY = 0

  function refreshKeybindings() {
    if (!bindProc.running) bindProc.running = true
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
        var key = menu.keyText(bind)
        var mods = menu.modText(Number(bind.modmask || 0))
        if (key === "" && mods === "") continue
        var shortcut = mods !== "" && key !== "" ? mods + " + " + key : (key || mods)
        var description = String(bind.description || "").trim()
        out.push({
          description: description,
          shortcut: shortcut
        })
      }
    } catch (e) {
      out = []
    }
    return out
  }

  function slotForMenu(name) {
    switch (name) {
    case "default-browser": return "browser"
    case "default-terminal": return "terminal"
    case "default-files": return "files"
    case "default-editor": return "editor"
    default: return ""
    }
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

  function itemFor(id) {
    if (id.indexOf("bind:") === 0) {
      var bind = menu.keybindings[parseInt(id.slice(5), 10)]
      if (!bind) return null
      return {
        label: bind.description !== "" ? bind.description : bind.shortcut,
        value: bind.description !== "" ? bind.shortcut : "",
        icon: "󰌌",
        valueWidth: 150,
        binding: true
      }
    }
    if (id.indexOf("choice:") === 0) {
      var appId = id.slice(7)
      var slot = slotForMenu(menu.activeMenu)
      var app = DesktopEntries.byId(appId)
      if (!app) return { label: appId, icon: "󰀻", choice: { slot: slot, id: appId } }
      return {
        label: app.name || appId,
        image: Quickshell.iconPath(app.icon, "application-x-executable"),
        selected: Config.apps && Config.apps[slot] === appId,
        choice: { slot: slot, id: appId }
      }
    }
    var entry = menu.items[id]
    if (!entry) return null
    if (entry.slot) {
      return {
        label: entry.label,
        icon: entry.icon,
        category: entry.category,
        slot: entry.slot,
        value: Config.appName(entry.slot)
      }
    }
    return entry
  }

  function currentIds() {
    if (menu.activeMenu === "root")
      return ["applications", "browser", "terminal", "files", "editor", "defaults", "keybindings", "system", "power"]

    if (menu.activeMenu === "defaults")
      return menu.items.defaults.submenu.concat(["back"])

    if (menu.activeMenu === "keybindings") {
      var bindIds = []
      for (var i = 0; i < menu.keybindings.length; i++) bindIds.push("bind:" + i)
      bindIds.push("back")
      return bindIds
    }

    var slot = menu.slotForMenu(menu.activeMenu)
    if (slot !== "") {
      var ids = []
      var apps = menu.appList(slot)
      for (var j = 0; j < apps.length; j++) ids.push("choice:" + apps[j].id)
      ids.push("back")
      return ids
    }

    var entry = menu.items[menu.activeMenu]
    var out = entry && entry.submenu ? entry.submenu.slice() : []
    if (menu.stack.length > 1) out.push("back")
    return out
  }

  function goBack() {
    if (menu.stack.length > 1) menu.stack = menu.stack.slice(0, -1)
    else menu.visible = false
  }

  function activate(id) {
    var entry = menu.itemFor(id)
    if (!entry) return

    if (entry.binding) return

    if (entry.choice) {
      Config.setApp(entry.choice.slot, entry.choice.id)
      menu.stack = ["root", "defaults"]
      return
    }
    if (entry.category) {
      menu.stack = menu.stack.concat([entry.category])
      return
    }
    if (entry.submenu) {
      menu.stack = menu.stack.concat([id])
      return
    }
    if (entry.action === "back") {
      menu.goBack()
      return
    }

    menu.visible = false
    menu.stack = ["root"]
    if (entry.popup) {
      if (menu.ui) menu.ui.openPopup(entry.popup)
      return
    }
    switch (entry.action) {
    case "launcher": Config.ipc("launcher", "toggle"); break
    case "browser": Config.openDefault("browser"); break
    case "terminal": Config.openDefault("terminal"); break
    case "files": Config.openDefault("files"); break
    case "editor": Config.openDefault("editor"); break
    case "lock": Quickshell.execDetached(["hyprlock"]); break
    case "logout": Quickshell.execDetached(["hyprctl", "eval", "hl.dispatch(hl.dsp.exit())"]); break
    case "reboot": Quickshell.execDetached(["systemctl", "reboot"]); break
    case "shutdown": Quickshell.execDetached(["systemctl", "poweroff"]); break
    }
  }

  Process {
    id: bindProc
    command: ["hyprctl", "binds", "-j"]
    stdout: StdioCollector {
      onStreamFinished: menu.keybindings = menu.parseBindings(text)
    }
  }

  IpcHandler {
    target: "menu"

    function toggle(): void {
      menu.visible = !menu.visible
      if (menu.visible) menu.stack = ["root"]
    }

    function open(): void {
      menu.visible = true
      menu.stack = ["root"]
    }

    function openPower(): void {
      menu.visible = true
      menu.stack = ["root", "power"]
    }

    function openDefaults(): void {
      menu.visible = true
      menu.stack = ["root", "defaults"]
    }

    function openDefaultsSlot(slot: string): void {
      if (slot !== "browser" && slot !== "terminal" && slot !== "files" && slot !== "editor") return
      menu.visible = true
      menu.stack = ["root", "defaults", "default-" + slot]
    }

    function openKeybindings(): void {
      menu.visible = true
      menu.stack = ["root", "keybindings"]
      menu.refreshKeybindings()
    }

    function setDefault(slot: string, id: string): void {
      if (slot !== "browser" && slot !== "terminal" && slot !== "files" && slot !== "editor") return
      Config.setApp(slot, id)
    }

    function close(): void {
      menu.visible = false
    }
  }

  MouseArea {
    anchors.fill: parent
    focus: true
    onClicked: menu.visible = false

    Keys.onEscapePressed: function(event) {
      menu.goBack()
      event.accepted = true
    }
  }

  PopupCard {
    id: card
    anchors.centerIn: parent
    width: menu.wideMenu ? Math.max(menu.cardWidth, 520) : menu.cardWidth
    height: flick.height + card.contentPadding * 2

    Flickable {
      id: flick
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.topMargin: card.contentPadding
      anchors.leftMargin: card.contentPadding
      anchors.rightMargin: card.contentPadding
      height: Math.min(list.implicitHeight, menu.maxListHeight)
      contentWidth: width
      contentHeight: list.implicitHeight
      boundsBehavior: Flickable.StopAtBounds
      flickableDirection: Flickable.VerticalFlick
      clip: true

      Column {
        id: list
        width: flick.width

        Repeater {
          model: menu.currentIds()

          Rectangle {
            id: row
            required property string modelData
            readonly property var entry: menu.itemFor(row.modelData)
            readonly property bool hasSubmenu: row.entry && (row.entry.submenu !== undefined || row.entry.category !== undefined)
            readonly property bool hasValue: row.entry && row.entry.value !== undefined && row.entry.value !== ""
            readonly property int valueWidth: row.entry && row.entry.valueWidth !== undefined ? row.entry.valueWidth : 112

            width: list.width
            height: menu.rowHeight
            radius: Config.value(Config.bar, "chipRadius", 3)
            color: hover.containsMouse ? Config.color("hoverFill", "#14ffffff") : "transparent"

            Image {
              visible: row.entry && row.entry.image !== undefined
              anchors.verticalCenter: parent.verticalCenter
              anchors.left: parent.left
              anchors.leftMargin: card.rowPadding
              width: card.iconSize
              height: card.iconSize
              source: row.entry && row.entry.image ? row.entry.image : ""
              sourceSize: Qt.size(card.iconSize, card.iconSize)
              fillMode: Image.PreserveAspectFit
            }

            Text {
              visible: !(row.entry && row.entry.image !== undefined)
              anchors.verticalCenter: parent.verticalCenter
              anchors.left: parent.left
              anchors.leftMargin: card.rowPadding
              width: card.iconSize
              horizontalAlignment: Text.AlignHCenter
              text: row.entry ? (row.entry.icon || "") : ""
              color: Config.color("muted", "#9a9a9a")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: menu.fontSize
            }

            Text {
              anchors.verticalCenter: parent.verticalCenter
              anchors.left: parent.left
              anchors.leftMargin: card.textInset
              anchors.right: parent.right
              anchors.rightMargin: card.rowPadding
                + (row.hasValue ? row.valueWidth + 6 : 0)
                + (row.hasSubmenu ? 18 : 0)
              elide: Text.ElideRight
              text: row.entry ? (row.entry.label || "") : ""
              color: row.entry && row.entry.selected
                ? Config.color("accent", "#f04a32")
                : Config.color("foreground", "#ffffff")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: menu.fontSize
            }

            Text {
              visible: row.hasValue
              anchors.verticalCenter: parent.verticalCenter
              anchors.right: parent.right
              anchors.rightMargin: card.rowPadding + (row.hasSubmenu ? 18 : 0)
              width: Math.min(implicitWidth, row.valueWidth)
              horizontalAlignment: Text.AlignRight
              elide: Text.ElideRight
              text: row.hasValue ? String(row.entry.value) : ""
              color: Config.color("muted", "#9a9a9a")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: Math.max(10, menu.fontSize - 3)
            }

            Text {
              anchors.verticalCenter: parent.verticalCenter
              anchors.right: parent.right
              anchors.rightMargin: card.rowPadding
              visible: row.hasSubmenu
              text: "\u203a"
              color: Config.color("muted", "#9a9a9a")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: menu.fontSize + 2
            }

            MouseArea {
              id: hover
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: menu.activate(row.modelData)
            }
          }
        }
      }
    }
  }
}
