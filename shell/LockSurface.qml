import QtQuick
import Quickshell
import "."

// One screen of the Numen lock. Rendered inside a WlSessionLockSurface; the
// shared LockContext keeps the password and the PAM conversation in sync
// between monitors.
SessionBackdrop {
  id: root

  required property LockContext context

  covered: root.context.succeeded

  // Border color eases between idle and focused instead of snapping.
  property color fieldStroke: input.activeFocus ? root.accent : root.border

  Behavior on fieldStroke {
    ColorAnimation { duration: root.motionFast }
  }

  Column {
    width: Math.min(380, root.width - 48)
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.top: parent.verticalCenter
    anchors.topMargin: 36
    spacing: 12

    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: 8

      NumenMark {
        anchors.verticalCenter: parent.verticalCenter
        size: 16
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Quickshell.env("USER") || ""
        color: root.foreground
        font.family: root.family
        font.pixelSize: 13
        font.letterSpacing: 1
      }
    }

    ChamferPanel {
      id: field
      width: parent.width
      height: 48
      chamfer: 4
      fill: root.surface
      stroke: root.fieldStroke
      strokeWidth: 1

      transform: Translate { id: shakeOffset }

      Text {
        id: glyph
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: "󰌾"
        color: input.activeFocus ? root.accent : root.muted
        font.family: root.family
        font.pixelSize: 15
      }

      TextInput {
        id: input
        anchors.left: glyph.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        verticalAlignment: TextInput.AlignVCenter
        focus: true
        enabled: !root.context.unlockInProgress
        color: root.foreground
        selectionColor: root.accent
        selectedTextColor: root.ink
        font.family: root.family
        font.pixelSize: 15
        echoMode: TextInput.Password
        passwordCharacter: "•"
        inputMethodHints: Qt.ImhSensitiveData
        onTextChanged: root.context.currentText = text
        onAccepted: root.context.tryUnlock()

        Text {
          anchors.verticalCenter: parent.verticalCenter
          visible: input.text === ""
          text: "Enter password"
          color: root.muted
          font: input.font
        }

        Connections {
          target: root.context
          function onCurrentTextChanged() {
            if (input.text !== root.context.currentText) input.text = root.context.currentText
          }
        }
      }
    }

    Text {
      id: hint

      anchors.horizontalCenter: parent.horizontalCenter
      text: root.context.showFailure
        ? root.context.failureText
        : (root.context.unlockInProgress ? "Unlocking…" : "Enter to unlock")
      color: root.context.showFailure ? root.urgent : root.muted
      font.family: root.family
      font.pixelSize: 11
      font.letterSpacing: 1

      Behavior on color {
        ColorAnimation { duration: root.motionFast }
      }

      // Every new message (hint, error, unlocking) fades back in.
      onTextChanged: hintPulse.restart()

      SequentialAnimation {
        id: hintPulse
        NumberAnimation {
          target: hint
          property: "opacity"
          from: 0.25
          to: 1
          duration: root.motionNormal
          easing.type: Easing.OutCubic
        }
      }
    }
  }

  Connections {
    target: root.context
    function onShowFailureChanged() {
      if (root.context.showFailure) shake.restart()
    }
  }

  // Wrong password: a short nudge, no bounce.
  SequentialAnimation {
    id: shake

    NumberAnimation { target: shakeOffset; property: "x"; to: 7; duration: 45 }
    NumberAnimation { target: shakeOffset; property: "x"; to: -7; duration: 60 }
    NumberAnimation { target: shakeOffset; property: "x"; to: 4; duration: 50 }
    NumberAnimation { target: shakeOffset; property: "x"; to: 0; duration: 45 }
  }
}
