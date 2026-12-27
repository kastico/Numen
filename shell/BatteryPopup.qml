import QtQuick
import QtQuick.Layouts
import Quickshell
import "."

PopupCard {
  id: root

  readonly property var rows: [
    { key: "mouse", icon: "󰍽", name: "Logitech G305" },
    { key: "headset", icon: "󰋋", name: "HyperX Cloud III" },
    { key: "keyboard", icon: "󰌌", name: "MonsGeek 2.4G" }
  ]
  readonly property var readings: ({
    "mouse": Services.mouseBattery,
    "headset": Services.headsetBattery,
    "keyboard": Services.keyboardBattery
  })

  function readingFor(key) {
    return root.readings[key] || ({ percent: null, charging: false })
  }

  function styleFor(key) {
    return Config.value(Config.battery, key, "icon")
  }

  function toggleStyle(key) {
    Quickshell.execDetached([
      Config.platformDir + "/settings", "set", "battery." + key,
      styleFor(key) === "percent" ? "icon" : "percent"
    ])
  }

  function levelIcon(percent, charging) {
    if (charging) return "󰂄"
    if (percent >= 60) return "󰁹"
    if (percent > 20) return "󰁻"
    return "󰂃"
  }

  function levelColor(percent, charging) {
    if (!charging && percent <= 15) return Config.color("urgent", "#e05a3a")
    if (!charging && percent <= 30) return Config.color("warning", "#c9893f")
    return Config.color("foreground", "#ffffff")
  }

  width: 360
  height: layout.implicitHeight + root.contentPadding * 2

  ColumnLayout {
    id: layout
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.topMargin: root.contentPadding
    anchors.leftMargin: root.contentPadding
    anchors.rightMargin: root.contentPadding
    spacing: 10

    Text {
      text: "Battery"
      color: Config.color("foreground", "#e6dfd1")
      font.family: Config.value(Config.font, "display", "DejaVu Serif")
      font.pixelSize: Config.value(Config.font, "titleSize", 16)
    }

    Repeater {
      model: root.rows

      delegate: Item {
        id: row
        required property var modelData
        readonly property var reading: root.readingFor(row.modelData.key)
        readonly property int percent: row.reading && row.reading.percent !== null && row.reading.percent !== undefined
          ? row.reading.percent
          : -1
        readonly property bool charging: row.reading ? row.reading.charging === true : false
        readonly property bool percentMode: root.styleFor(row.modelData.key) === "percent"

        Layout.fillWidth: true
        implicitHeight: 42

        Rectangle {
          anchors.fill: parent
          radius: Config.value(Config.bar, "chipRadius", 3)
          color: hover.containsMouse ? Config.color("hoverFill", "#14e6dfd1") : "transparent"
        }

        MouseArea {
          id: hover
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.toggleStyle(row.modelData.key)
        }

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: 6
          anchors.rightMargin: 6
          spacing: 10

          Text {
            text: row.modelData.icon
            color: Config.color("foreground", "#ffffff")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: Config.value(Config.font, "size", 14)
          }

          ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
              text: row.modelData.name
              color: Config.color("foreground", "#e6dfd1")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: Config.value(Config.font, "size", 11)
            }
            Text {
              text: row.percent < 0
                ? "offline"
                : row.percent + "%" + (row.charging ? "  ·  charging" : "")
              color: Config.color("muted", "#8b918f")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: Config.value(Config.font, "size", 10)
            }
          }

          Text {
            visible: row.percent >= 0
            text: root.levelIcon(row.percent, row.charging)
            color: root.levelColor(row.percent, row.charging)
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: Config.value(Config.font, "size", 14)
          }

          Rectangle {
            implicitWidth: 58
            implicitHeight: 20
            radius: 10
            color: row.percentMode
              ? Config.color("selectedFill", "#26f04a32")
              : Config.color("hoverFill", "#14e6dfd1")
            border.width: 1
            border.color: row.percentMode
              ? Config.color("accent", "#f04a32")
              : Config.color("border", "#2a3035")

            Text {
              anchors.centerIn: parent
              text: row.percentMode ? "percent" : "icon"
              color: row.percentMode
                ? Config.color("accent", "#f04a32")
                : Config.color("muted", "#8b918f")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 9
            }
          }
        }
      }
    }

    Text {
      Layout.fillWidth: true
      text: "Click a device to switch its bar readout between icon and percent."
      color: Config.color("muted", "#8b918f")
      wrapMode: Text.WordWrap
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: 9
    }
  }
}
