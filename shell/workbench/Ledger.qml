import QtQuick
import ".."

// Layout 4 - Ledger: one narrow column, no rail, everything inline.
Item {
  id: view

  property var host: null
  readonly property int preferredWidth: 560
  implicitHeight: column.implicitHeight

  Column {
    id: column
    width: parent.width
    spacing: 8

    QueryBox {
      width: parent.width
      host: view.host
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Config.color("border", "#2a3035")
    }

    ResultList {
      host: view.host
    }

    Text {
      text: (view.host ? view.host.visibleIds.length : 0) + " entries · ⏎ acts · esc backs out"
      color: Config.color("muted", "#8b918f")
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: 9
    }
  }
}
