import QtQuick
import "../.."

// Style 8 - Rune: almost nothing. The chosen app's initial as a huge ghost
// glyph, the spoken name in the middle, one line of truth under it.
Item {
  id: view

  property var host: null
  readonly property var current: view.host ? view.host.current : null

  Text {
    anchors.centerIn: parent
    text: view.current ? String(view.current.name).slice(0, 1) : "✧"
    color: Config.color("accent", "#f04a32")
    opacity: 0.08
    font.family: Config.value(Config.font, "display", "DejaVu Serif")
    font.pixelSize: 460
    font.bold: true
  }

  Column {
    anchors.centerIn: parent
    spacing: 12

    QueryLine {
      anchors.horizontalCenter: parent.horizontalCenter
      host: view.host
      size: 30
      placeholder: "…"
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: view.current ? view.current.name : ""
      color: Config.color("muted", "#8b918f")
      font.family: Config.value(Config.font, "display", "DejaVu Serif")
      font.pixelSize: 16
      font.italic: true
    }
  }

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 90
    text: "⌁ " + (view.host ? view.host.count : 0) + " answers · enter to cast"
    color: Config.color("muted", "#8b918f")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 10
    opacity: 0.8
  }
}
