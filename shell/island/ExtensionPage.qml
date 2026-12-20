import QtQuick
import QtQuick.Layouts
import Quickshell
import ".."
import "widgetMeta.js" as Meta

// The content of a widget's popup, embedded inside the Island as a page.
// The original popup QML is reused with its own card background removed and
// its width bound to the Island surface; widgets without a detail popup show
// their live widget in a simple page instead.
Item {
  id: page

  property string widgetId: ""
  property var ui
  property var notifier

  readonly property string popupFile: page.popupFor(page.widgetId)
  readonly property real contentHeight: Math.max(88, surface.height + 4)

  function popupFor(id) {
    switch (String(id || "")) {
    case "Audio": return "AudioPopup.qml"
    case "Network": return "NetworkPopup.qml"
    case "Bluetooth": return "BluetoothPopup.qml"
    case "Display": return "DisplayPopup.qml"
    case "System": return "SystemPopup.qml"
    case "AiUsage": return "AiUsagePopup.qml"
    case "Notifications": return "NotificationsPopup.qml"
    default: return ""
    }
  }

  Flickable {
    id: flick
    anchors.fill: parent
    clip: true
    contentWidth: width
    contentHeight: surface.height
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick
    interactive: contentHeight > height

    Rectangle {
      id: surface
      width: flick.width - 8
      height: loader.item ? loader.item.height : page.popupFile === "" ? 84 : 88
      radius: 16
      color: Config.color("islandSurface", "#12ffffff")
      border.width: 1
      border.color: Config.color("islandHairline", "#1fffffff")
      clip: true

      Loader {
        id: loader
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        source: page.popupFile !== "" ? Qt.resolvedUrl("../" + page.popupFile) : ""
        onLoaded: {
          if (!item) return
          item.width = Qt.binding(function() { return surface.width })
          if ("color" in item) item.color = "transparent"
          if ("border" in item) {
            item.border.width = 0
            item.border.color = "transparent"
          }
          if ("notifier" in item) item.notifier = page.notifier
          if ("ui" in item) item.ui = page.ui
        }
      }

      RowLayout {
        visible: page.popupFile === ""
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 12

        WidgetHost {
          modelData: page.widgetId
          ui: page.ui
          notifier: page.notifier
        }

        Text {
          Layout.fillWidth: true
          text: Meta.titleFor(page.widgetId)
          color: Config.color("foreground", "#ffffff")
          elide: Text.ElideRight
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 12
          font.bold: true
        }
      }
    }
  }

  Rectangle {
    visible: flick.contentHeight > flick.height
    width: 3
    height: Math.max(18, flick.height * flick.height / Math.max(1, flick.contentHeight))
    radius: 1.5
    color: Config.color("islandScroll", "#33ffffff")
    x: flick.width - 3
    y: flick.contentHeight > flick.height
      ? flick.contentY / (flick.contentHeight - flick.height) * (flick.height - height)
      : 0
  }
}
