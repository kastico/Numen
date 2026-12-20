import QtQuick
import QtQuick.Shapes

// The hanging notch silhouette (same construction as Vorssaint's NotchShape):
// small concave shoulders at the top edge and large rounded bottom corners.
Item {
  id: root

  property color fill: "#101010"
  property color stroke: "transparent"
  property real strokeWidth: 1

  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer
    antialiasing: true

    ShapePath {
      fillColor: root.fill
      strokeColor: root.stroke
      strokeWidth: root.strokeWidth
      joinStyle: ShapePath.RoundJoin

      PathSvg { path: root.notchPath() }
    }
  }

  function notchPath() {
    var W = root.width
    var H = root.height
    if (W <= 0 || H <= 0) return "M0 0Z"

    var k = 0.55228475
    var shoulder = Math.min(14, H * 0.19)
    var radius = Math.max(0, Math.min(Math.min(28, H * 0.34), H / 2, (W - 2 * shoulder) / 2))
    function f(n) { return Math.round(n * 100) / 100 }

    var s = f(shoulder)
    var r = f(radius)
    var w = f(W)
    var h = f(H)
    var ws = f(W - shoulder)
    var sk = f(shoulder * k)
    var ws1 = f(W - shoulder - shoulder * (1 - k))
    var sr = f(shoulder + radius)
    var sr1 = f(shoulder + radius * (1 - k))
    var shr = f(H - radius * (1 - k))

    return "M0 0 L" + w + " 0"
      + " C" + f(W - sk) + " 0 " + ws + " " + sk + " " + ws + " " + s
      + " L" + ws + " " + f(H - radius)
      + " C" + ws + " " + shr + " " + ws1 + " " + h + " " + f(W - shoulder - radius) + " " + h
      + " L" + sr + " " + h
      + " C" + sr1 + " " + h + " " + s + " " + shr + " " + s + " " + f(H - radius)
      + " L" + s + " " + s
      + " C" + s + " " + sk + " " + sk + " 0 0 0 Z"
  }
}
