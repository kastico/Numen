import QtQuick
import ".."

// The Island's home: a grid of module tiles. Vorssaint-style gallery, but
// purely presentational: the Island decides what each tile opens.
Item {
  id: gallery

  property var tiles: []
  property string query: ""
  property int columns: 5
  property int tileHeight: 62
  property int gap: 8
  property int selected: 0
  signal open(string id)

  readonly property var filtered: {
    var q = String(gallery.query || "").trim().toLowerCase()
    if (q === "") return gallery.tiles
    var out = []
    for (var i = 0; i < gallery.tiles.length; i++) {
      var tile = gallery.tiles[i]
      if (String(tile.title).toLowerCase().indexOf(q) >= 0
          || String(tile.id).toLowerCase().indexOf(q) >= 0) out.push(tile)
    }
    return out
  }
  readonly property int rows: Math.ceil(gallery.filtered.length / gallery.columns)
  readonly property int contentHeight: gallery.filtered.length === 0
    ? 108
    : gallery.rows * gallery.tileHeight + (gallery.rows - 1) * gallery.gap

  implicitHeight: gallery.contentHeight

  onFilteredChanged: if (gallery.selected >= gallery.filtered.length) {
    gallery.selected = Math.max(0, gallery.filtered.length - 1)
  }

  function move(dx, dy) {
    var count = gallery.filtered.length
    if (count === 0) return
    var next = gallery.selected + dx + dy * gallery.columns
    gallery.selected = Math.max(0, Math.min(count - 1, next))
  }

  function openSelected() {
    if (gallery.selected >= 0 && gallery.selected < gallery.filtered.length) {
      gallery.open(gallery.filtered[gallery.selected].id)
    }
  }

  Grid {
    id: grid
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    columns: gallery.columns
    spacing: gallery.gap
    rowSpacing: gallery.gap

    Repeater {
      model: gallery.filtered

      Rectangle {
        id: tile
        required property var modelData
        required property int index
        readonly property bool hovered: tileMouse.containsMouse
        readonly property bool current: gallery.selected === tile.index
        width: (grid.width - (gallery.columns - 1) * gallery.gap) / gallery.columns
        height: gallery.tileHeight
        radius: 16
        color: tile.hovered || tile.current
          ? Config.color("islandSurfaceHover", "#1affffff")
          : Config.color("islandSurface", "#12ffffff")
        border.width: 1
        border.color: tile.current
          ? Config.color("accent", "#f04a32")
          : (tile.hovered
            ? Config.color("islandHairlineStrong", "#40ffffff")
            : Config.color("islandHairline", "#1fffffff"))

        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }

        Column {
          anchors.centerIn: parent
          width: parent.width - 12
          spacing: 5

          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: tile.modelData.glyph || "◆"
            color: tile.hovered || tile.current
              ? Config.color("accent", "#f04a32")
              : Config.color("foreground", "#ffffff")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 19
          }

          Text {
            width: parent.width
            text: tile.modelData.title || tile.modelData.id
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            color: Config.color("muted", "#9a9a9a")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 9
          }
        }

        MouseArea {
          id: tileMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: {
            gallery.selected = tile.index
            gallery.open(tile.modelData.id)
          }
        }
      }
    }
  }

  Text {
    visible: gallery.filtered.length === 0
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    height: 108
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    text: "nothing matches “" + gallery.query + "”"
    color: Config.color("muted", "#9a9a9a")
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 11
  }
}
