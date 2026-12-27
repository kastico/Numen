import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "."

// One anchored popup at a time, opened from a bar widget. Menus stay separate.
PanelWindow {
  id: host

  property var ui
  property var notifier

  readonly property int fallbackMargin: Config.value(Config.bar, "padding", 8)
  readonly property int barHeight: Config.value(Config.bar, "height", 31)

  visible: host.ui !== undefined && host.ui.popup !== ""
  color: "transparent"
  anchors { top: true; left: true; right: true; bottom: true }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: host.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

  function popupSource(name) {
    switch (name) {
    case "audio": return "AudioPopup.qml"
    case "network": return "NetworkPopup.qml"
    case "bluetooth": return "BluetoothPopup.qml"
    case "battery": return "BatteryPopup.qml"
    case "notifications": return "NotificationsPopup.qml"
    case "system": return "SystemPopup.qml"
    case "display": return "DisplayPopup.qml"
    case "ai": return "AiUsagePopup.qml"
    case "sandboxes": return "SandboxesPopup.qml"
    default: return ""
    }
  }

  onVisibleChanged: if (host.visible) scrim.forceActiveFocus()

  IpcHandler {
    target: "popup"

    function toggle(name: string): void { if (host.ui) host.ui.togglePopup(name) }
    function open(name: string): void { if (host.ui) host.ui.openPopup(name) }
    function close(): void { if (host.ui) host.ui.closePopup() }
  }

  MouseArea {
    id: scrim
    anchors.fill: parent
    focus: true
    onClicked: if (host.ui) host.ui.closePopup()
    Keys.onEscapePressed: function(event) {
      if (host.ui) host.ui.closePopup()
      event.accepted = true
    }
  }

  Item {
    id: slot
    readonly property bool hasAnchor: host.ui && host.ui.popupAnchorX >= 0
    x: slot.hasAnchor
      ? Math.max(host.fallbackMargin, Math.min(host.width - slot.width - host.fallbackMargin, host.ui.popupAnchorX - slot.width / 2))
      : host.width - slot.width - host.fallbackMargin
    y: slot.hasAnchor && host.ui.popupAnchorY >= 0
      ? host.ui.popupAnchorY + 4
      : host.barHeight + 4
    width: popupLoader.item ? popupLoader.item.width : 0
    height: popupLoader.item ? popupLoader.item.height : 0

    MouseArea {
      anchors.fill: parent
      onClicked: {}
    }

    Loader {
      id: popupLoader
      source: host.ui && host.ui.popup !== "" ? Qt.resolvedUrl(host.popupSource(host.ui.popup)) : ""
      onLoaded: {
        if (!item) return
        if ("ui" in item) item.ui = host.ui
        if ("notifier" in item) item.notifier = host.notifier
      }
    }
  }
}
