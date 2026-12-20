import QtQuick
import "."

// Numen's sigil: the quintessence from the alchemical table — an outer ring,
// an upward fire triangle and a point at the center.
Item {
  id: root

  property color color: Config.color("accent", "#f04a32")
  property real size: 14

  implicitWidth: root.size
  implicitHeight: root.size

  onColorChanged: canvas.requestPaint()

  Canvas {
    id: canvas
    anchors.fill: parent
    antialiasing: true

    onPaint: {
      var ctx = getContext("2d")
      ctx.reset()
      var s = Math.min(width, height)
      if (s <= 0) return
      var cx = width / 2
      var cy = height / 2
      ctx.strokeStyle = root.color
      ctx.fillStyle = root.color
      ctx.lineWidth = Math.max(1, s * 0.09)
      ctx.lineJoin = "round"
      ctx.lineCap = "round"

      ctx.beginPath()
      ctx.arc(cx, cy, s * 0.43, 0, Math.PI * 2)
      ctx.stroke()

      ctx.beginPath()
      ctx.moveTo(cx, cy - s * 0.32)
      ctx.lineTo(cx + s * 0.31, cy + s * 0.26)
      ctx.lineTo(cx - s * 0.31, cy + s * 0.26)
      ctx.closePath()
      ctx.stroke()

      ctx.beginPath()
      ctx.arc(cx, cy + s * 0.09, s * 0.1, 0, Math.PI * 2)
      ctx.fill()
    }

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
  }
}
