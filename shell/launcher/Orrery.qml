import QtQuick
import Quickshell
import ".."

// Style 6 - Orrery: three rings, one per kind, the chosen body lit and named
// at the center.
Item {
  id: view

  property var host: null

  readonly property var rings: [
    { kind: "app", radius: 200 },
    { kind: "action", radius: 146 },
    { kind: "widget", radius: 94 }
  ]

  function ringItems(kind) {
    if (!view.host) return []
    return view.host.results.filter(function(entry) { return entry.kind === kind }).slice(0, 12)
  }

  Item {
    anchors.centerIn: parent
    width: 460
    height: 460

    Repeater {
      model: view.rings

      Item {
        id: ring
        required property var modelData
        readonly property int ringRadius: ring.modelData.radius
        readonly property var bodies: view.ringItems(ring.modelData.kind)

        anchors.fill: parent

        Rectangle {
          anchors.centerIn: parent
          width: ring.ringRadius * 2
          height: width
          radius: width / 2
          color: "transparent"
          border.width: 1
          border.color: Config.color("islandHairline", "#26f04a32")
          opacity: 0.45
        }

        Repeater {
          model: ring.bodies

          Item {
            id: body
            required property var modelData
            required property int index

            readonly property real angle: -Math.PI / 2 + body.index * (2 * Math.PI / Math.max(1, ring.bodies.length))
            readonly property bool picked: view.host ? body.modelData === view.host.current : false

            width: 30
            height: 30
            x: 230 + Math.cos(body.angle) * ring.ringRadius - width / 2
            y: 230 + Math.sin(body.angle) * ring.ringRadius - height / 2
            scale: body.picked ? 1.3 : 0.85
            Behavior on scale { NumberAnimation { duration: 120 } }

            Rectangle {
              anchors.fill: parent
              radius: width / 2
              color: Config.color("islandSurface", "#12e6dfd1")
              border.width: 1
              border.color: body.picked
                ? Config.color("accent", "#f04a32")
                : Config.color("islandHairline", "#26f04a32")
            }

            Image {
              anchors.centerIn: parent
              width: 18
              height: 18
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
              font.pixelSize: 10
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: if (view.host) {
                view.host.selected = view.host.results.indexOf(body.modelData)
                view.host.launch(body.modelData)
              }
            }
          }
        }
      }
    }

    Column {
      anchors.centerIn: parent
      width: 150
      spacing: 4

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: "☉"
        color: Config.color("accent", "#f04a32")
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 22
      }

      Text {
        width: parent.width
        text: view.host && view.host.current ? view.host.current.name : "…"
        color: Config.color("foreground", "#e6dfd1")
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        font.family: Config.value(Config.font, "display", "DejaVu Serif")
        font.pixelSize: 14
      }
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
