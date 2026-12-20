import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "."

// Centered command menu opened from the Numen sigil.
PanelWindow {
  id: menu

  property var ui

  visible: false
  color: "transparent"
  anchors { top: true; left: true; right: true; bottom: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  readonly property int cardWidth: Config.value(Config.tokens.menu, "width", 360)
  readonly property int rowHeight: Config.value(Config.tokens.menu, "rowHeight", 42)
  readonly property int fontSize: Config.value(Config.tokens.menu, "fontSize", 15)
  property var stack: ["root"]

  readonly property var items: ({
    "applications": { label: "Applications", icon: "󰀻", action: "launcher" },
    "browser": { label: "Browser", icon: "󰖟", action: "browser" },
    "terminal": { label: "Terminal", icon: "󰆍", action: "terminal" },
    "files": { label: "Files", icon: "󰉋", action: "files" },
    "editor": { label: "Editor", icon: "󰏫", action: "editor" },
    "defaults": { label: "Defaults", icon: "󰒓", submenu: ["default-browser", "default-terminal", "default-files", "default-editor"] },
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

  readonly property string activeMenu: stack[stack.length - 1]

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
    // Keep the current choice visible even if it does not match the heuristic.
    var currentId = Config.apps ? String(Config.apps[slot] || "") : ""
    if (currentId !== "" && !seen[currentId]) {
      var currentApp = DesktopEntries.byId(currentId)
      if (currentApp) out.push(currentApp)
    }
    out.sort(function(a, b) { return String(a.name || a.id).localeCompare(String(b.name || b.id)) })
    return out
  }

  function itemFor(id) {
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
      return ["applications", "browser", "terminal", "files", "editor", "defaults", "system", "power"]

    if (menu.activeMenu === "defaults")
      return menu.items.defaults.submenu.concat(["back"])

    var slot = menu.slotForMenu(menu.activeMenu)
    if (slot !== "") {
      var ids = []
      var apps = menu.appList(slot)
      for (var i = 0; i < apps.length; i++) ids.push("choice:" + apps[i].id)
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
    width: menu.cardWidth
    height: column.implicitHeight + card.contentPadding * 2

    Column {
      id: column
      anchors { top: parent.top; left: parent.left; right: parent.right; topMargin: card.contentPadding; leftMargin: card.contentPadding; rightMargin: card.contentPadding }

      Repeater {
        model: menu.currentIds()

        Rectangle {
          id: row
          required property string modelData
          readonly property var entry: menu.itemFor(row.modelData)
          readonly property bool hasSubmenu: row.entry && (row.entry.submenu !== undefined || row.entry.category !== undefined)
          readonly property bool hasValue: row.entry && row.entry.value !== undefined && row.entry.value !== ""

          width: column.width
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
              + (row.hasValue ? 118 : 0)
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
            width: Math.min(implicitWidth, 112)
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
