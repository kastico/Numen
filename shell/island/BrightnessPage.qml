import QtQuick
import QtQuick.Layouts
import ".."

// Backlight level, read and written through platform/brightness.
Item {
  id: page

  property int percent: 0
  property bool available: true
  signal moved(int value)

  readonly property int contentHeight: 96

  implicitHeight: page.contentHeight

  Rectangle {
    width: parent.width
    height: page.contentHeight
    radius: 16
    color: Config.color("islandSurface", "#12ffffff")
    border.width: 1
    border.color: Config.color("islandHairline", "#1fffffff")
    opacity: page.available ? 1 : 0.45

    Column {
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.leftMargin: 14
      anchors.rightMargin: 14
      anchors.verticalCenter: parent.verticalCenter
      spacing: 10

      RowLayout {
        width: parent.width
        spacing: 10

        Text {
          text: "☀"
          color: Config.color("accent", "#f04a32")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 17
        }

        Text {
          text: "Light"
          color: Config.color("foreground", "#ffffff")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 11
        }

        Item { Layout.fillWidth: true }

        Text {
          text: page.available ? page.percent + "%" : "no backlight"
          color: Config.color("muted", "#9a9a9a")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 10
        }
      }

      MiniSlider {
        width: parent.width
        value: page.percent / 100
        opacity: page.available ? 1 : 0.4
        enabled: page.available
        onMoved: function(value) { page.moved(Math.round(value * 100)) }
      }
    }
  }
}
