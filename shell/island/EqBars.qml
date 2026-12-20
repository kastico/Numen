import QtQuick
import ".."

// Tiny equalizer for the compact wing: three bars bouncing while playing.
Row {
  id: root

  property color tint: Config.color("accent", "#f04a32")
  property bool moving: true
  height: 12
  spacing: 2

  Repeater {
    model: [4, 9, 6]

    Rectangle {
      required property int index
      required property int modelData
      width: 2
      height: modelData
      y: Math.round((root.height - height) / 2)
      radius: 1
      color: root.tint

      SequentialAnimation on height {
        loops: Animation.Infinite
        running: root.moving
        NumberAnimation {
          from: 3
          to: 11 - root.index
          duration: 360 + root.index * 110
          easing.type: Easing.InOutSine
        }
        NumberAnimation {
          from: 11 - root.index
          to: 4 + root.index
          duration: 420 + root.index * 90
          easing.type: Easing.InOutSine
        }
      }
    }
  }
}
