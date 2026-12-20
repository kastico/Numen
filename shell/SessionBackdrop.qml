import QtQuick
import "."

// Shared look for Numen's session screens (lock and greeter): ink field,
// sigil watermark, clock and footer. Screens extend it and add their form.
Item {
  id: root

  property date now: new Date()
  // Set by a screen when it fades to ink (unlock, launch).
  property bool covered: false

  readonly property color ink: Config.color("background", "#0e1114")
  readonly property color foreground: Config.color("foreground", "#e6dfd1")
  readonly property color muted: Config.color("muted", "#8b918f")
  readonly property color accent: Config.color("accent", "#f04a32")
  readonly property color urgent: Config.color("urgent", "#e05a3a")
  readonly property color surface: Config.color("surface", "#171d21")
  readonly property color border: Config.color("border", "#2a3035")
  readonly property string family: Config.value(Config.font, "family", "monospace")
  readonly property string display: Config.value(Config.font, "display", root.family)
  readonly property int motionFast: Config.value(Config.motion, "fast", 120)
  readonly property int motionNormal: Config.value(Config.motion, "normal", 200)
  readonly property int motionSlow: Config.value(Config.motion, "slow", 280)

  // Entrance: everything fades in and the clock settles down a few pixels.
  Component.onCompleted: entrance.start()

  ParallelAnimation {
    id: entrance

    NumberAnimation {
      target: root
      property: "opacity"
      from: 0
      to: 1
      duration: root.motionSlow
      easing.type: Easing.OutCubic
    }
    NumberAnimation {
      target: clockOffset
      property: "y"
      from: 10
      to: 0
      duration: root.motionSlow + 80
      easing.type: Easing.OutCubic
    }
  }

  Timer {
    interval: 1000
    running: true
    repeat: true
    onTriggered: root.now = new Date()
  }

  Rectangle {
    anchors.fill: parent
    color: root.ink
  }

  // The sigil as a quiet watermark, so the screen still reads as Numen.
  NumenMark {
    anchors.centerIn: parent
    size: Math.min(root.width, root.height) * 0.45
    color: root.accent
    opacity: 0.035
  }

  Column {
    id: clock

    transform: Translate { id: clockOffset }

    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.top
    anchors.topMargin: Math.round(root.height * 0.16)
    spacing: 8

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: Qt.formatTime(root.now, "HH:mm")
      color: root.foreground
      font.family: root.display
      font.pixelSize: Math.max(44, Math.min(root.width, root.height) * 0.10)
      font.letterSpacing: 2
      renderType: Text.NativeRendering
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: Qt.formatDate(root.now, "dddd d MMMM").toUpperCase()
      color: root.muted
      font.family: root.family
      font.pixelSize: 11
      font.letterSpacing: 4
    }

    Item {
      width: 1
      height: 10
    }

    Rectangle {
      anchors.horizontalCenter: parent.horizontalCenter
      width: 48
      height: 1
      color: Config.color("barHairline", "#33f04a32")
    }
  }

  Item {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 28
    width: footer.width
    height: footer.height

    Row {
      id: footer
      spacing: 8

      NumenMark {
        anchors.verticalCenter: parent.verticalCenter
        size: 12
        color: root.muted
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: "Numen"
        color: root.muted
        font.family: root.family
        font.pixelSize: 10
        font.letterSpacing: 3
      }
    }
  }

  // Fade to ink before the session is released (unlock) or replaced (launch).
  // Above everything, but only while it is actually fading.
  Rectangle {
    z: 100
    anchors.fill: parent
    color: root.ink
    opacity: root.covered ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
      NumberAnimation { duration: root.motionNormal; easing.type: Easing.InCubic }
    }
  }
}
