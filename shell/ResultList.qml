import QtQuick
import "."

// The scrolling result list every menu layout uses. Registers itself with the
// host so selection changes can keep the chosen row in view.
Flickable {
  id: root

  property var host: null

  width: parent ? parent.width : 0
  implicitHeight: Math.min(list.implicitHeight, root.host ? root.host.maxListHeight : 540)
  contentWidth: width
  contentHeight: list.implicitHeight
  boundsBehavior: Flickable.StopAtBounds
  flickableDirection: Flickable.VerticalFlick
  clip: true

  Component.onCompleted: if (root.host) root.host.listView = root
  Component.onDestruction: if (root.host && root.host.listView === root) root.host.listView = null

  Column {
    id: list
    width: root.width

    Repeater {
      model: root.host ? root.host.visibleIds : []

      WorkbenchRow {
        host: root.host
        entryId: modelData
        entry: root.host ? root.host.itemFor(modelData) : null
        rowIndex: index
        selected: root.host ? index === root.host.selected : false
      }
    }

    Text {
      visible: root.host && root.host.visibleIds.length === 0
      width: list.width
      height: 64
      verticalAlignment: Text.AlignVCenter
      horizontalAlignment: Text.AlignHCenter
      text: root.host && root.host.query !== "" ? "No matches" : "Nothing here"
      color: Config.color("muted", "#8b918f")
      font.family: Config.value(Config.font, "family", "monospace")
      font.pixelSize: 12
    }
  }
}
