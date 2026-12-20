import QtQuick
import Quickshell
import ".."

// Style 7 - Vortex: the chosen entry at the eye of a double spiral, its
// neighbours winding outward.
Item {
  id: view

  property var host: null

  readonly property int span: 10
  readonly property int selected: view.host ? view.host.selected : 0
  readonly property int base: Math.max(0, view.selected - view.span)
  readonly property var slice: view.host
    ? view.host.results.slice(view.base, view.selected + view.span + 1)
    : []
  readonly property int hub: 520

  Item {
    anchors.centerIn: parent
    width: view.hub
    height: view.hub

    Repeater {
      model: view.slice

      Item {
        id: body
        required property var modelData
        required property int index

        readonly property int offset: body.index - (view.selected - view.base)
        readonly property real angle: body.offset * 0.72 - Math.PI / 2
        readonly property real radius: Math.abs(body.offset) * 30

        width: 44
        height: 44
        x: view.hub / 2 + Math.cos(body.angle) * body.radius - width / 2
        y: view.hub / 2 + Math.sin(body.angle) * body.radius - height / 2
        z: 30 - Math.abs(body.offset)
        scale: body.offset === 0 ? 1.3 : Math.max(0.45, 0.95 - Math.abs(body.offset) * 0.045)
        opacity: body.offset === 0 ? 1 : Math.max(0.12, 0.85 - Math.abs(body.offset) * 0.07)

        Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 160 } }

        Rectangle {
          anchors.fill: parent
          radius: width / 2
          color: Config.color("islandSurface", "#12e6dfd1")
          border.width: 1
          border.color: body.offset === 0
            ? Config.color("accent", "#f04a32")
            : Config.color("islandHairline", "#26f04a32")
        }

        Image {
          anchors.centerIn: parent
          width: 22
          height: 22
          visible: String(body.modelData.icon || "") !== ""
          source: visible ? Quickshell.iconPath(body.modelData.icon, "application-x-executable") : ""
          sourceSize: Qt.size(width, height)
          fillMode: Image.PreserveAspectFit
        }

        Text {
          anchors.centerIn: parent
          visible: String(body.modelData.icon || "") === ""
          text: String(body.modelData.glyph || "✦")
          color: Config.color("muted", "#8b918f")
          font.family: Config.value(Config.font, "family", "monospace")
          font.pixelSize: 11
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: if (view.host) {
            view.host.selected = view.base + body.index
            view.host.launch(body.modelData)
          }
        }
      }
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.verticalCenter: parent.verticalCenter
      anchors.verticalCenterOffset: 92
      width: 200
      horizontalAlignment: Text.AlignHCenter
      text: view.host && view.host.current ? view.host.current.name : "…"
      color: Config.color("foreground", "#e6dfd1")
      elide: Text.ElideRight
      font.family: Config.value(Config.font, "display", "DejaVu Serif")
      font.pixelSize: 14
    }
  }

  QueryLine {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 70
    host: view.host
    size: 14
  }
}
