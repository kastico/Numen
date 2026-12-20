import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "."

// Detail pages for Workbench → Settings. Every section is a set of reusable
// focusable controls: Tab moves between rows, Left/Right adjusts, Enter acts,
// Esc returns to the Settings section list.
FocusScope {
  id: root

  property var workbench
  readonly property string section: workbench ? String(workbench.page || "") : ""
  readonly property var barTokens: Config.tokens.bar || ({})
  readonly property var launcherTokens: Config.tokens.launcher || ({})
  readonly property var workbenchTokens: Config.tokens.workbench || ({})
  readonly property var windowTokens: Config.tokens.window || ({})
  readonly property var fontTokens: Config.tokens.font || ({})
  readonly property var installedFamilies: Qt.fontFamilies()

  // A short, usable picker: only families that are actually installed.
  function familyOptions(preferred) {
    var out = []
    for (var i = 0; i < preferred.length; i++) {
      if (preferred[i] === "monospace" || root.installedFamilies.indexOf(preferred[i]) >= 0)
        out.push({ value: preferred[i], label: preferred[i] === "monospace" ? "Mono (default)" : preferred[i] })
    }
    return out.length > 0 ? out : [{ value: "monospace", label: "Mono" }]
  }
  readonly property var motionTokens: Config.tokens.motion || ({})

  property var extensionList: []
  property var workspaceList: []
  property var clientList: []
  property var devToolCategories: []
  property string devToolsManager: ""
  property alias devToolQuery: devToolSearch.text
  readonly property string devToolsFilter: workbench ? String(workbench.devToolsFilter || "") : ""

  readonly property var workspaceRows: buildWorkspaceRows()

  readonly property var devToolSections: {
    var q = devToolQuery.trim().toLowerCase()
    var wanted = devToolsFilter
    var out = []
    for (var i = 0; i < devToolCategories.length; i++) {
      var cat = devToolCategories[i]
      if (wanted !== "" && String(cat.id || "").indexOf(wanted) !== 0) continue
      var tools = []
      var list = cat.tools || []
      for (var j = 0; j < list.length; j++) {
        var tool = list[j]
        var hay = (String(tool.name || "") + " " + String(tool.id || "") + " " + String(tool.hint || "") + " " + String(cat.label || "")).toLowerCase()
        if (q === "" || hay.indexOf(q) >= 0) tools.push(tool)
      }
      if (tools.length > 0) out.push({ id: cat.id, label: cat.label, glyph: cat.glyph, tools: tools })
    }
    return out
  }

  readonly property int devToolCount: {
    var n = 0
    for (var i = 0; i < devToolCategories.length; i++) n += (devToolCategories[i].tools || []).length
    return n
  }

  property string fontTarget: "body"
  property string fontQuery: ""
  readonly property string bodyFamily: String(Config.value(root.fontTokens, "family", "monospace"))
  readonly property string displayFamily: String(Config.value(root.fontTokens, "display", "DejaVu Serif"))
  readonly property var fontFamilies: {
    var list = Qt.fontFamilies()
    list.sort()
    return list
  }
  readonly property var fontMatches: {
    var q = root.fontQuery.trim().toLowerCase()
    var out = []
    for (var i = 0; i < root.fontFamilies.length && out.length < 60; i++) {
      var family = String(root.fontFamilies[i])
      if (q === "" || family.toLowerCase().indexOf(q) >= 0) out.push(family)
    }
    return out
  }

  width: parent ? parent.width : 0
  implicitHeight: Math.min(content.implicitHeight, 540)
  height: implicitHeight
  focus: true

  onSectionChanged: {
    scroll.contentY = 0
    if (section === "settings-extensions") refreshExtensions()
    if (section === "settings-workspaces") refreshWorkspaces()
    if (section === "settings-devtools") {
      refreshDevTools()
      focusDevToolSearch()
    } else {
      devToolQuery = ""
    }
    if (section === "settings-fonts") focusFontSearch()
  }
  Component.onCompleted: {
    refreshExtensions()
    if (section === "settings-workspaces") refreshWorkspaces()
    if (section === "settings-devtools") {
      refreshDevTools()
      focusDevToolSearch()
    }
  }

  Keys.onEscapePressed: function(event) {
    if (workbench) workbench.goBack()
    event.accepted = true
  }

  function setToken(path, value) {
    Quickshell.execDetached([Config.platformDir + "/settings", "set", path, String(value)])
  }

  function setAccent(color) {
    Quickshell.execDetached([Config.platformDir + "/settings", "accent", String(color)])
  }

  function setBackground(color) {
    Quickshell.execDetached([Config.platformDir + "/settings", "background", String(color)])
  }

  function toggleBarWidget(id) {
    Quickshell.execDetached([Config.platformDir + "/settings", "toggle", "bar.right", String(id)])
  }

  function editFile(path) {
    Quickshell.execDetached([Config.platformDir + "/defaults", "edit", String(path)])
  }

  function openFolder(path) {
    Quickshell.execDetached(["xdg-open", String(path)])
  }

  function inBarRight(id) {
    var list = Config.bar && Config.bar.right ? Config.bar.right : []
    for (var i = 0; i < list.length; i++)
      if (String(list[i]) === String(id)) return true
    return false
  }

  function workspaceModeGlyph(layout) {
    if (layout === "scrolling") return "󰝥"
    if (layout === "floating") return "󰔶"
    return "󱓻"
  }

  function buildWorkspaceRows() {
    var map = ({})
    var wsList = Array.isArray(root.workspaceList) ? root.workspaceList : []
    for (var i = 0; i < wsList.length; i++) {
      var w = wsList[i]
      if (!w || w.id === undefined) continue
      var id = Number(w.id)
      if (id <= 0) continue
      map[id] = {
        id: id,
        layout: String(w.tiledLayout || "dwindle"),
        active: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === id,
        apps: []
      }
    }
    var clients = Array.isArray(root.clientList) ? root.clientList : []
    for (var j = 0; j < clients.length; j++) {
      var c = clients[j]
      if (!c || !c.workspace) continue
      var cid = Number(c.workspace.id || 0)
      if (cid <= 0) continue
      if (!map[cid]) {
        map[cid] = {
          id: cid,
          layout: String(c.workspace.tiledLayout || "dwindle"),
          active: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === cid,
          apps: []
        }
      }
      var title = String(c.title || "").trim()
      var cls = String(c.class || c.initialClass || "").trim()
      var label = title !== "" ? title : (cls !== "" ? cls : "Window")
      if (cls !== "" && title !== "" && title.toLowerCase().indexOf(cls.toLowerCase()) < 0)
        label = cls + " — " + title
      map[cid].apps.push(label)
    }
    var out = []
    for (var key in map) out.push(map[key])
    out.sort(function(a, b) { return a.id - b.id })
    return out
  }

  function focusWorkspace(id) {
    var ws = String(Number(id))
    Quickshell.execDetached(["hyprctl", "eval", 'hl.dispatch(hl.dsp.focus({ workspace = "' + ws + '" }))'])
    if (workbench) workbench.visible = false
  }

  function refreshExtensions() {
    if (!extProc.running) extProc.running = true
  }

  function refreshWorkspaces() {
    if (!wsProc.running) wsProc.running = true
    if (!clientsProc.running) clientsProc.running = true
  }

  function refreshDevTools() {
    if (!devToolsProc.running) devToolsProc.running = true
  }

  function focusDevToolSearch() {
    Qt.callLater(function() {
      if (section === "settings-devtools") devToolSearch.forceActiveFocus()
    })
  }

  function focusFontSearch() {
    Qt.callLater(function() {
      if (section === "settings-fonts") fontSearch.forceActiveFocus()
    })
  }

  function applyFont(family) {
    root.setToken(root.fontTarget === "display" ? "font.display" : "font.family", family)
  }

  function runDevTool(tool, action) {
    if (!tool || !tool.available) return
    Quickshell.execDetached(Config.terminal.concat([Config.platformDir + "/dev-tools", "apply", String(action), String(tool.id)]))
  }

  Process {
    id: extProc
    command: [Config.platformDir + "/island-widgets", "list"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          var data = JSON.parse(text)
          var out = []
          var available = Array.isArray(data.available) ? data.available : []
          for (var i = 0; i < available.length; i++) {
            var item = available[i]
            if (!item || !item.id) continue
            if (item.id === "Menu" || item.id === "Workspaces" || item.id === "Island") continue
            out.push(item)
          }
          root.extensionList = out
        } catch (e) {
          root.extensionList = []
        }
      }
    }
  }

  Process {
    id: wsProc
    command: ["hyprctl", "workspaces", "-j"]
    stdout: StdioCollector {
      onStreamFinished: {
        try { root.workspaceList = JSON.parse(text) } catch (e) { root.workspaceList = [] }
      }
    }
  }

  Process {
    id: clientsProc
    command: ["hyprctl", "clients", "-j"]
    stdout: StdioCollector {
      onStreamFinished: {
        try { root.clientList = JSON.parse(text) } catch (e) { root.clientList = [] }
      }
    }
  }

  Timer {
    interval: 2000
    running: root.section === "settings-workspaces"
    repeat: true
    onTriggered: root.refreshWorkspaces()
  }

  Process {
    id: devToolsProc
    command: [Config.platformDir + "/dev-tools", "list"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          var data = JSON.parse(text)
          root.devToolCategories = Array.isArray(data.categories) ? data.categories : []
          root.devToolsManager = String(data.manager || "")
        } catch (e) {
          root.devToolCategories = []
        }
      }
    }
  }

  Timer {
    interval: 4000
    running: root.section === "settings-devtools" && root.workbench && root.workbench.visible
    repeat: true
    onTriggered: root.refreshDevTools()
  }

  Flickable {
    id: scroll
    anchors.fill: parent
    contentWidth: width
    contentHeight: content.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick
    clip: true

    Column {
      id: content
      width: scroll.width - 8
      spacing: 4

      // ---------------------------------------------------------------- Bar
      Column {
        visible: root.section === "settings-bar"
        width: parent.width
        spacing: 4

        Text { text: "LAYOUT"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        SettingStep {
          label: "Bar height"; hint: "Outer height of the bar strip"
          value: Config.value(root.barTokens, "height", 31); min: 22; max: 44; suffix: "px"
          onChanged: function(next) { root.setToken("bar.height", next) }
        }
        SettingStep {
          label: "Bar padding"; hint: "Space at the left and right ends"
          value: Config.value(root.barTokens, "padding", 8); min: 0; max: 24; suffix: "px"
          onChanged: function(next) { root.setToken("bar.padding", next) }
        }
        SettingStep {
          label: "Widget spacing"; hint: "Gap between instruments"
          value: Config.value(root.barTokens, "spacing", 6); min: 0; max: 16; suffix: "px"
          onChanged: function(next) { root.setToken("bar.spacing", next) }
        }
        SettingStep {
          label: "Workspace spacing"; hint: "Gap between workspace chips"
          value: Config.value(root.barTokens, "workspaceSpacing", 2); min: 0; max: 12; suffix: "px"
          onChanged: function(next) { root.setToken("bar.workspaceSpacing", next) }
        }
        SettingStep {
          label: "Chip radius"; hint: "Corner softness of bar buttons and workspace hover"
          value: Config.value(root.barTokens, "chipRadius", 2); min: 0; max: 10; suffix: "px"
          onChanged: function(next) { root.setToken("bar.chipRadius", next) }
        }
        SettingAction {
          label: "Edit bar zones"; hint: "Left, center and right lists"
          value: "Tokens → bar.left / center / right"
          onTriggered: root.editFile(Config.userDir + "/tokens.json")
        }
      }

      // --------------------------------------------------------- Extensions
      Column {
        visible: root.section === "settings-extensions"
        width: parent.width
        spacing: 4

        Text { text: "BAR INSTRUMENTS"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        Text {
          width: parent.width
          text: "Toggle widgets and extensions on the right side of the bar. Changes apply live."
          color: Config.color("muted", "#8b918f")
          wrapMode: Text.WordWrap
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 10
        }
        Repeater {
          model: root.extensionList
          SettingToggle {
            required property var modelData
            label: modelData.title || modelData.id
            hint: (modelData.kind === "builtin" ? "Built-in instrument" : (modelData.kind === "widget" ? "User widget" : "Extension")) + " · " + modelData.id
            checked: root.inBarRight(modelData.id)
            onToggled: root.toggleBarWidget(modelData.id)
          }
        }
        SettingAction {
          label: "Open extensions folder"; hint: Config.userDir + "/extensions"
          onTriggered: root.openFolder(Config.userDir + "/extensions")
        }
        SettingAction {
          label: "Island content"; hint: "Choose widgets, badges, music wings and alert toggles in the Island Settings tab"
          onTriggered: {
            if (root.workbench) root.workbench.visible = false
            Quickshell.execDetached([Config.platformDir + "/action", "run", "ui.island"])
          }
        }
        Text {
          visible: root.extensionList.length === 0
          text: "No widgets found in shell/widgets, ~/.config/numen/widgets or extensions."
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 11
        }
      }

      // ------------------------------------------------------------- Menus
      Column {
        visible: root.section === "settings-menus"
        width: parent.width
        spacing: 4

        Text { text: "WORKBENCH"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        SettingStep {
          label: "Width"; hint: "Workbench card width"
          value: Config.value(root.workbenchTokens, "width", 780); min: 600; max: 1100; step: 20; suffix: "px"
          onChanged: function(next) { root.setToken("workbench.width", next) }
        }
        SettingStep {
          label: "Sidebar width"; hint: "Width of the intent group rail"
          value: Config.value(root.workbenchTokens, "sidebarWidth", 196); min: 150; max: 280; step: 4; suffix: "px"
          onChanged: function(next) { root.setToken("workbench.sidebarWidth", next) }
        }
        SettingStep {
          label: "Row height"; hint: "Height of each command row"
          value: Config.value(root.workbenchTokens, "rowHeight", 52); min: 40; max: 72; step: 2; suffix: "px"
          onChanged: function(next) { root.setToken("workbench.rowHeight", next) }
        }
        SettingStep {
          label: "Font size"; hint: "Command row text size"
          value: Config.value(root.workbenchTokens, "fontSize", 15); min: 11; max: 19; suffix: "px"
          onChanged: function(next) { root.setToken("workbench.fontSize", next) }
        }
        SettingStep {
          label: "List height"; hint: "Maximum height before scrolling"
          value: Config.value(root.workbenchTokens, "maxHeight", 540); min: 280; max: 800; step: 20; suffix: "px"
          onChanged: function(next) { root.setToken("workbench.maxHeight", next) }
        }

        Text { text: "LAUNCHER"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        SettingStep {
          label: "Launcher width"; hint: "Width of the application search card"
          value: Config.value(root.launcherTokens, "width", 720); min: 480; max: 1000; step: 20; suffix: "px"
          onChanged: function(next) { root.setToken("launcher.width", next) }
        }
        SettingStep {
          label: "Result count"; hint: "How many applications are listed"
          value: Config.value(root.launcherTokens, "maxResults", 9); min: 5; max: 16
          onChanged: function(next) { root.setToken("launcher.maxResults", next) }
        }
        SettingStep {
          label: "Result row height"; hint: "Height of each application row"
          value: Config.value(root.launcherTokens, "rowHeight", 40); min: 30; max: 60; step: 2; suffix: "px"
          onChanged: function(next) { root.setToken("launcher.rowHeight", next) }
        }
        SettingStep {
          label: "Result font size"; hint: "Text size in the launcher"
          value: Config.value(root.launcherTokens, "fontSize", 15); min: 11; max: 19; suffix: "px"
          onChanged: function(next) { root.setToken("launcher.fontSize", next) }
        }
      }

      // ----------------------------------------------------------- Typefaces
      Column {
        visible: root.section === "settings-fonts"
        width: parent.width
        spacing: 4

        Text { text: "TYPEFACES"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        Text {
          width: parent.width
          text: "Every family installed on this desktop, drawn in itself. Pick the slot, then the font."
          color: Config.color("muted", "#8b918f")
          wrapMode: Text.WordWrap
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 10
        }
        SettingChoice {
          label: "Apply to"; hint: "Body text or display headings"
          value: root.fontTarget
          options: [
            { value: "body", label: "Body" },
            { value: "display", label: "Display" }
          ]
          onChanged: function(next) { root.fontTarget = next }
        }
        Rectangle {
          width: parent.width
          height: 34
          radius: 2
          color: Config.color("surface", "#171d21")
          border.width: 1
          border.color: fontSearch.activeFocus ? Config.color("accent", "#f04a32") : Config.color("border", "#2a3035")

          Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 10
            text: "󰍉"
            color: Config.color("muted", "#8b918f")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 13
          }

          TextInput {
            id: fontSearch
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 34
            anchors.right: parent.right
            anchors.rightMargin: 10
            color: Config.color("foreground", "#e6dfd1")
            selectionColor: Config.color("accent", "#f04a32")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 13
            clip: true
            onTextChanged: root.fontQuery = text
            Keys.onEscapePressed: function(event) {
              if (text !== "") text = ""
              else if (root.workbench) root.workbench.goBack()
              event.accepted = true
            }

            Text {
              visible: fontSearch.text === ""
              anchors.verticalCenter: parent.verticalCenter
              text: "Search " + root.fontFamilies.length + " typefaces…"
              color: Config.color("muted", "#8b918f")
              font: fontSearch.font
            }
          }
        }
        Repeater {
          model: root.fontMatches

          Item {
            id: fontRow
            required property string modelData
            readonly property bool isBody: fontRow.modelData === root.bodyFamily
            readonly property bool isDisplay: fontRow.modelData === root.displayFamily

            width: parent.width
            height: 28

            Rectangle {
              anchors.fill: parent
              color: fontHover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent"
            }

            Text {
              anchors.left: parent.left
              anchors.leftMargin: 8
              anchors.right: parent.right
              anchors.rightMargin: 70
              anchors.verticalCenter: parent.verticalCenter
              text: fontRow.modelData
              color: fontRow.isBody || fontRow.isDisplay
                ? Config.color("accent", "#f04a32")
                : Config.color("foreground", "#e6dfd1")
              elide: Text.ElideRight
              font.family: fontRow.modelData
              font.pixelSize: 13
            }

            Text {
              anchors.right: parent.right
              anchors.rightMargin: 8
              anchors.verticalCenter: parent.verticalCenter
              text: fontRow.isBody ? "body" : (fontRow.isDisplay ? "display" : "")
              color: Config.color("accent", "#f04a32")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 9
            }

            MouseArea {
              id: fontHover
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.applyFont(fontRow.modelData)
            }
          }
        }
        Text {
          text: "Showing " + root.fontMatches.length + " of " + root.fontFamilies.length + " · type to narrow"
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 9
        }
      }

      // ------------------------------------------------------------- Numen
      Column {
        visible: root.section === "settings-numen"
        width: parent.width
        spacing: 4

        Text { text: "COLORS"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        SettingChoice {
          label: "Accent"; hint: "Focus, selection and active states"
          value: String(Config.color("accent", "#f04a32")).toLowerCase()
          options: [
            { value: "#f04a32", label: "Red", swatch: "#f04a32" },
            { value: "#d6a84b", label: "Brass", swatch: "#d6a84b" },
            { value: "#56b7a5", label: "Verdigris", swatch: "#56b7a5" },
            { value: "#a678de", label: "Amethyst", swatch: "#a678de" }
          ]
          onChanged: function(next) { root.setAccent(next) }
        }
        SettingChoice {
          label: "Background"; hint: "Bar and Island ink tone"
          value: String(Config.color("background", "#0e1114")).toLowerCase()
          options: [
            { value: "#0e1114", label: "Ink", swatch: "#0e1114" },
            { value: "#16191d", label: "Obsidian", swatch: "#16191d" },
            { value: "#0b1020", label: "Midnight", swatch: "#0b1020" },
            { value: "#14100d", label: "Espresso", swatch: "#14100d" }
          ]
          onChanged: function(next) { root.setBackground(next) }
        }
        SettingAction {
          label: "All color tokens"; hint: "Muted, surfaces and island details"
          value: "Edit tokens"
          onTriggered: root.editFile(Config.userDir + "/tokens.json")
        }

        Text { text: "TYPOGRAPHY"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        SettingChoice {
          label: "Body typeface"; hint: "Everything that is not a title"
          value: Config.value(root.fontTokens, "family", "monospace")
          options: root.familyOptions(["Hasklug Nerd Font Mono", "DejaVu Sans Mono", "Noto Sans Mono", "Adwaita Mono", "monospace"])
          onChanged: function(next) { root.setToken("font.family", next) }
        }
        SettingChoice {
          label: "Display typeface"; hint: "Headings, titles and group names"
          value: Config.value(root.fontTokens, "display", "DejaVu Serif")
          options: root.familyOptions(["P052", "C059", "URW Bookman", "DejaVu Serif", "monospace"])
          onChanged: function(next) { root.setToken("font.display", next) }
        }
        SettingStep {
          label: "Text size"; hint: "Body text size"
          value: Config.value(root.fontTokens, "size", 12); min: 10; max: 16; suffix: "px"
          onChanged: function(next) { root.setToken("font.size", next) }
        }
        SettingStep {
          label: "Title size"; hint: "Lens and page titles"
          value: Config.value(root.fontTokens, "titleSize", 16); min: 13; max: 26; suffix: "px"
          onChanged: function(next) { root.setToken("font.titleSize", next) }
        }
        Rectangle {
          width: parent.width
          height: 66
          radius: 2
          color: Config.color("islandSurface", "#12e6dfd1")
          border.width: 1
          border.color: Config.color("border", "#2a3035")

          Column {
            anchors.centerIn: parent
            spacing: 2

            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: "Numen ✦ Workbench"
              color: Config.color("foreground", "#e6dfd1")
              font.family: Config.value(root.fontTokens, "display", "DejaVu Serif")
              font.pixelSize: Config.value(root.fontTokens, "titleSize", 16)
            }

            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              text: "abcdefghij · 0123456789"
              color: Config.color("muted", "#8b918f")
              font.family: Config.value(root.fontTokens, "family", "monospace")
              font.pixelSize: Config.value(root.fontTokens, "size", 12)
            }
          }
        }
        SettingAction {
          label: "Installed typefaces"; hint: "Every font on this desktop, previewed"
          value: "Browse"
          onTriggered: if (root.workbench) root.workbench.page = "settings-fonts"
        }
        SettingAction {
          label: "All font tokens"; hint: "Family, sizes and anything else"
          value: "Edit tokens"
          onTriggered: root.editFile(Config.userDir + "/tokens.json")
        }

        Text { text: "SURFACES"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        SettingStep {
          label: "Card padding"; hint: "Space inside every lens and Workbench card"
          value: Config.value(root.windowTokens, "padding", 14); min: 8; max: 24; suffix: "px"
          onChanged: function(next) { root.setToken("window.padding", next) }
        }
        SettingStep {
          label: "Row padding"; hint: "Horizontal inset for icons inside rows"
          value: Config.value(root.windowTokens, "rowPadding", 8); min: 2; max: 16; suffix: "px"
          onChanged: function(next) { root.setToken("window.rowPadding", next) }
        }
        SettingStep {
          label: "Icon size"; hint: "Leading icon box in rows"
          value: Config.value(root.windowTokens, "iconSize", 18); min: 14; max: 24; suffix: "px"
          onChanged: function(next) { root.setToken("window.iconSize", next) }
        }
        SettingStep {
          label: "Row height"; hint: "Default list row height"
          value: Config.value(root.windowTokens, "rowHeight", 30); min: 24; max: 48; step: 2; suffix: "px"
          onChanged: function(next) { root.setToken("window.rowHeight", next) }
        }
        SettingStep {
          label: "Chamfer"; hint: "Cut-corner size on cards and lenses"
          value: Config.value(root.windowTokens, "chamfer", 4); min: 0; max: 12; suffix: "px"
          onChanged: function(next) { root.setToken("window.chamfer", next) }
        }

        Text { text: "MOTION"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        SettingStep {
          label: "Fast motion"; hint: "Hover and small transitions"
          value: Config.value(root.motionTokens, "fast", 120); min: 60; max: 240; step: 10; suffix: "ms"
          onChanged: function(next) { root.setToken("motion.fast", next) }
        }
        SettingStep {
          label: "Normal motion"; hint: "Menus and lenses"
          value: Config.value(root.motionTokens, "normal", 200); min: 100; max: 400; step: 10; suffix: "ms"
          onChanged: function(next) { root.setToken("motion.normal", next) }
        }
        SettingStep {
          label: "Slow motion"; hint: "Large surface transitions"
          value: Config.value(root.motionTokens, "slow", 280); min: 160; max: 600; step: 20; suffix: "ms"
          onChanged: function(next) { root.setToken("motion.slow", next) }
        }
      }

      // -------------------------------------------------------- Workspaces
      Column {
        visible: root.section === "settings-workspaces"
        width: parent.width
        spacing: 6

        Text { text: "OPEN APPS PER WORKSPACE"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        Text {
          width: parent.width
          text: "Live from Hyprland. Enter or click a workspace to focus it."
          color: Config.color("muted", "#8b918f")
          wrapMode: Text.WordWrap
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 10
        }

        Repeater {
          model: root.workspaceRows

          Rectangle {
            id: wsRow
            required property var modelData

            width: content.width
            height: wsInner.implicitHeight + 16
            radius: 2
            color: wsRow.activeFocus ? Config.color("selectedFill", "#26f04a32") : (wsHover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : Config.color("surface", "#171d21"))
            border.width: wsRow.activeFocus ? 1 : 0
            border.color: Config.color("accent", "#f04a32")
            activeFocusOnTab: true

            Column {
              id: wsInner
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              spacing: 4

              Item {
                width: parent.width
                height: 20

                Row {
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: 8

                  Text {
                    text: wsRow.modelData.id
                    color: Config.color("foreground", "#e6dfd1")
                    font.family: Config.value(Config.font, "family", "monospace")
                    font.pixelSize: 13
                    font.bold: true
                  }
                  Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.workspaceModeGlyph(wsRow.modelData.layout)
                    color: Config.color("accent", "#f04a32")
                    font.family: Config.value(Config.font, "family", "monospace")
                    font.pixelSize: 12
                  }
                  Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: wsRow.modelData.active
                    text: "active"
                    color: Config.color("accent", "#f04a32")
                    font.family: Config.value(Config.font, "family", "monospace")
                    font.pixelSize: 10
                  }
                }

                Text {
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  text: wsRow.modelData.apps.length + (wsRow.modelData.apps.length === 1 ? " app" : " apps")
                  color: Config.color("muted", "#8b918f")
                  font.family: Config.value(Config.font, "family", "monospace")
                  font.pixelSize: 10
                }
              }

              Text {
                width: parent.width
                text: wsRow.modelData.apps.length > 0 ? wsRow.modelData.apps.join("  ·  ") : "Empty workspace"
                color: Config.color("muted", "#8b918f")
                wrapMode: Text.WordWrap
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 11
              }
            }

            MouseArea {
              id: wsHover
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: {
                wsRow.forceActiveFocus()
                root.focusWorkspace(wsRow.modelData.id)
              }
            }

            Keys.onReturnPressed: root.focusWorkspace(wsRow.modelData.id)
            Keys.onEnterPressed: root.focusWorkspace(wsRow.modelData.id)
            Keys.onSpacePressed: root.focusWorkspace(wsRow.modelData.id)
          }
        }

        Text {
          visible: root.workspaceRows.length === 0
          text: "No workspaces reported"
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 11
        }
      }

      // ---------------------------------------------------------- Dev Tools
      Column {
        visible: root.section === "settings-devtools"
        width: parent.width
        spacing: 4

        Text { text: "DEV TOOLS"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        Text {
          width: parent.width
          text: "Install or remove common development tools. Installs open in your terminal" + (root.devToolsManager !== "" ? " through " + root.devToolsManager : "") + "; the list refreshes as packages land."
          color: Config.color("muted", "#8b918f")
          wrapMode: Text.WordWrap
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 10
        }
        Rectangle {
          width: parent.width
          height: 34
          radius: 2
          color: Config.color("surface", "#171d21")
          border.width: 1
          border.color: devToolSearch.activeFocus ? Config.color("accent", "#f04a32") : Config.color("border", "#2a3035")

          Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 10
            text: "󰍉"
            color: Config.color("muted", "#8b918f")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 13
          }

          TextInput {
            id: devToolSearch
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 34
            anchors.right: parent.right
            anchors.rightMargin: 10
            color: Config.color("foreground", "#e6dfd1")
            selectionColor: Config.color("accent", "#f04a32")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 13
            clip: true
            Keys.onEscapePressed: function(event) {
              if (text !== "") text = ""
              else if (root.workbench) root.workbench.goBack()
              event.accepted = true
            }

            Text {
              visible: devToolSearch.text === ""
              anchors.verticalCenter: parent.verticalCenter
              text: "Search " + root.devToolCount + " tools…"
              color: Config.color("muted", "#8b918f")
              font: devToolSearch.font
            }
          }
        }
        Repeater {
          model: root.devToolSections
          Column {
            required property var modelData
            width: parent.width
            spacing: 4

            Text {
              text: (modelData.glyph ? modelData.glyph + "  " : "") + String(modelData.label || "").toUpperCase()
              color: Config.color("muted", "#8b918f")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 9
              font.bold: true
              font.letterSpacing: 1
            }
            Repeater {
              model: modelData.tools || []
              SettingAction {
                required property var modelData
                label: modelData.name || modelData.id
                hint: modelData.note ? (modelData.hint + " · " + modelData.note) : modelData.hint
                value: !modelData.available ? "unavailable" : (modelData.installed ? "installed · remove" : "install")
                onTriggered: root.runDevTool(modelData, modelData.installed ? "uninstall" : "install")
              }
            }
          }
        }
        Text {
          visible: root.devToolCategories.length === 0
          text: "Loading tools..."
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 11
        }
        Text {
          visible: root.devToolCategories.length > 0 && root.devToolSections.length === 0
          text: "No tools match \"" + root.devToolQuery + "\""
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 11
        }
      }

      // ------------------------------------------------------------ Files
      Column {
        visible: root.section === "settings-files"
        width: parent.width
        spacing: 4

        Text { text: "CONFIG FILES"; color: Config.color("accent", "#f04a32"); font.family: Config.value(Config.font, "family", "monospace"); font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
        Text {
          width: parent.width
          text: "Edits are live-reloaded. Files open in your default editor."
          color: Config.color("muted", "#8b918f")
          wrapMode: Text.WordWrap
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 10
        }
        SettingAction {
          label: "User overrides"; hint: "~/.config/numen/tokens.json — your tweaks to theme, layout and spacing"
          value: "tokens.json"
          onTriggered: root.editFile(Config.userDir + "/tokens.json")
        }
        SettingAction {
          label: "Shell defaults"; hint: "shell/tokens.json — the shipped defaults and layout"
          value: "tokens.json"
          onTriggered: root.editFile(Quickshell.shellPath("tokens.json"))
        }
        SettingAction {
          label: "Default apps"; hint: "~/.config/numen/apps.json — browser, terminal, files, editor"
          value: "apps.json"
          onTriggered: root.editFile(Config.userDir + "/apps.json")
        }
        SettingAction {
          label: "Action overrides"; hint: "~/.config/numen/actions.json — add or replace Workbench groups"
          value: "actions.json"
          onTriggered: root.editFile(Config.userDir + "/actions.json")
        }
        SettingAction {
          label: "Hyprland session"; hint: "~/.config/hypr/hyprland.lua — Numen startup and shortcuts"
          value: "hyprland.lua"
          onTriggered: root.editFile((Quickshell.env("HOME") || "") + "/.config/hypr/hyprland.lua")
        }
        SettingAction {
          label: "User config folder"; hint: "~/.config/numen — open in your file manager"
          onTriggered: root.openFolder(Config.userDir)
        }
        SettingAction {
          label: "Numen source"; hint: "shell/ — QML source and built-in widgets"
          onTriggered: root.openFolder(Quickshell.shellPath("."))
        }
      }
    }
  }
}
