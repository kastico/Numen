import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "."

PanelWindow {
  id: launcher

  visible: false
  color: Config.color("scrim", "#80191919")
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  property var results: []
  property int selected: 0

  function filter(query) {
    var q = query.toLowerCase()
    var all = DesktopEntries.applications && DesktopEntries.applications.values ? DesktopEntries.applications.values : []
    var max = Config.value(Config.launcher, "maxResults", 9)
    var out = []
    for (var i = 0; i < all.length && out.length < max; i++) {
      var app = all[i]
      if (!q || String(app.name || "").toLowerCase().indexOf(q) >= 0) out.push(app)
    }
    launcher.results = out
    launcher.selected = 0
  }

  function launch(app) {
    if (!app) return
    var command = app.command && app.command.length > 0 ? app.command : ["gtk-launch", app.id]
    Quickshell.execDetached(command)
    launcher.visible = false
  }

  IpcHandler {
    target: "launcher"

    function toggle(): void {
      if (launcher.visible) {
        launcher.visible = false
        return
      }
      search.text = ""
      launcher.filter("")
      launcher.visible = true
      search.forceActiveFocus()
    }

    function open(): void {
      if (!launcher.visible) toggle()
    }

    function close(): void {
      launcher.visible = false
    }
  }

  // The application list loads asynchronously; re-filter when it arrives.
  Connections {
    target: DesktopEntries.applications
    function onValuesChanged() {
      if (launcher.visible) launcher.filter(search.text)
    }
  }

  MouseArea {
    anchors.fill: parent
    onClicked: launcher.visible = false
  }

  PopupCard {
    id: card
    anchors.centerIn: parent
    width: Config.value(Config.launcher, "width", 720)
    height: column.implicitHeight + card.contentPadding * 2

    Column {
      id: column
      anchors { top: parent.top; left: parent.left; right: parent.right; topMargin: card.contentPadding; leftMargin: card.contentPadding; rightMargin: card.contentPadding }
      spacing: 3

      Item {
        width: parent.width
        height: Config.value(Config.launcher, "rowHeight", 40) + 4

        Text {
          anchors.verticalCenter: parent.verticalCenter
          anchors.left: parent.left
          anchors.leftMargin: card.rowPadding
          width: card.iconSize
          horizontalAlignment: Text.AlignHCenter
          text: "󰍉"
          color: Config.color("muted", "#9a9a9a")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: Config.value(Config.font, "size", 12)
        }

        TextInput {
          id: search
          anchors.verticalCenter: parent.verticalCenter
          anchors.left: parent.left
          anchors.leftMargin: card.textInset
          anchors.right: parent.right
          color: Config.color("foreground", "#ffffff")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: Config.value(Config.launcher, "fontSize", 15) + 1
          onTextChanged: launcher.filter(text)
          Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Escape) {
              launcher.visible = false
              event.accepted = true
            } else if (event.key === Qt.Key_Down) {
              launcher.selected = Math.min(launcher.selected + 1, launcher.results.length - 1)
              event.accepted = true
            } else if (event.key === Qt.Key_Up) {
              launcher.selected = Math.max(launcher.selected - 1, 0)
              event.accepted = true
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
              if (launcher.selected >= 0) launcher.launch(launcher.results[launcher.selected])
              event.accepted = true
            }
          }

          Text {
            visible: search.text === ""
            anchors.fill: parent
            verticalAlignment: Text.AlignVCenter
            text: "Search applications…"
            color: Config.color("muted", "#9a9a9a")
            font: search.font
          }
        }
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Config.color("border", "#333333")
      }

      Repeater {
        model: launcher.results

        Rectangle {
          id: entry
          required property var modelData
          required property int index

          width: column.width
          height: Config.value(Config.launcher, "rowHeight", 40)
          radius: Config.value(Config.bar, "chipRadius", 3)
          color: entry.index === launcher.selected
            ? Config.color("selectedFill", "#14ffffff")
            : (hover.containsMouse ? Config.color("hoverFill", "#14ffffff") : "transparent")

          Image {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: card.rowPadding
            width: card.iconSize
            height: card.iconSize
            sourceSize: Qt.size(card.iconSize, card.iconSize)
            source: Quickshell.iconPath(entry.modelData.icon, "application-x-executable")
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: card.textInset
            text: entry.modelData.name
            color: entry.index === launcher.selected
              ? Config.color("selectedText", "#f04a32")
              : Config.color("foreground", "#ffffff")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: Config.value(Config.launcher, "fontSize", 15)
          }

          MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: launcher.launch(entry.modelData)
          }
        }
      }
    }
  }
}
