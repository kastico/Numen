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
    "terminal": { label: "Terminal", icon: "󰆍", action: "terminal" },
    "files": { label: "Files", icon: "󰉋", action: "files" },
    "system": { label: "System", icon: "󰒓", submenu: ["display", "sound", "network", "bluetooth", "notifications", "monitor", "ai"] },
    "power": { label: "Power", icon: "󰐥", submenu: ["lock", "logout", "reboot", "shutdown"] },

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

  function currentIds() {
    if (menu.activeMenu === "root") return ["applications", "terminal", "files", "system", "power"]
    var entry = menu.items[menu.activeMenu]
    var ids = entry && entry.submenu ? entry.submenu.slice() : []
    if (menu.stack.length > 1) ids.push("back")
    return ids
  }

  function goBack() {
    if (menu.stack.length > 1) menu.stack = menu.stack.slice(0, -1)
    else menu.visible = false
  }

  function activate(id) {
    var entry = menu.items[id]
    if (!entry) return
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
    case "terminal": Quickshell.execDetached(Config.value(Config.tokens, "terminalApp", ["ghostty"])); break
    case "files": Quickshell.execDetached(["dolphin"]); break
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
          readonly property var entry: menu.items[row.modelData]

          width: column.width
          height: menu.rowHeight
          radius: Config.value(Config.bar, "chipRadius", 3)
          color: hover.containsMouse ? Config.color("hoverFill", "#14ffffff") : "transparent"

          Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: card.rowPadding
            width: card.iconSize
            horizontalAlignment: Text.AlignHCenter
            text: row.entry ? row.entry.icon : ""
            color: Config.color("muted", "#9a9a9a")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: menu.fontSize
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: card.textInset
            text: row.entry ? row.entry.label : ""
            color: Config.color("foreground", "#ffffff")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: menu.fontSize
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: card.rowPadding
            visible: row.entry && row.entry.submenu !== undefined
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
