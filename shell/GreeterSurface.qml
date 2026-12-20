import QtQuick
import "."

// The Numen login form. Drawn inside the greeter's full-screen window; all
// state and the greetd conversation come from GreeterContext.
SessionBackdrop {
  id: root

  required property GreeterContext context

  covered: root.context.launching

  // Border colors ease between idle and focused instead of snapping.
  property color userStroke: userInput.activeFocus ? root.accent : root.border
  property color passwordStroke: passwordInput.activeFocus ? root.accent : root.border

  Behavior on userStroke {
    ColorAnimation { duration: root.motionFast }
  }
  Behavior on passwordStroke {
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
        text: "Numen"
        color: root.foreground
        font.family: root.family
        font.pixelSize: 13
        font.letterSpacing: 2
      }
    }

    ChamferPanel {
      id: userField
      width: parent.width
      height: 44
      chamfer: 4
      fill: root.surface
      stroke: root.userStroke
      strokeWidth: 1

      Text {
        id: userGlyph
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: "󰀄"
        color: userInput.activeFocus ? root.accent : root.muted
        font.family: root.family
        font.pixelSize: 15
      }

      TextInput {
        id: userInput
        anchors.left: userGlyph.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        verticalAlignment: TextInput.AlignVCenter
        enabled: !root.context.busy
        color: root.foreground
        selectionColor: root.accent
        selectedTextColor: root.ink
        font.family: root.family
        font.pixelSize: 15
        text: root.context.user
        onTextChanged: root.context.user = text
        onAccepted: passwordInput.forceActiveFocus()

        Text {
          anchors.verticalCenter: parent.verticalCenter
          visible: userInput.text === ""
          text: "User"
          color: root.muted
          font: userInput.font
        }
      }
    }

    ChamferPanel {
      id: passwordField
      width: parent.width
      height: 48
      chamfer: 4
      fill: root.surface
      stroke: root.passwordStroke
      strokeWidth: 1

      transform: Translate { id: shakeOffset }

      Text {
        id: passwordGlyph
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: "󰌾"
        color: passwordInput.activeFocus ? root.accent : root.muted
        font.family: root.family
        font.pixelSize: 15
      }

      TextInput {
        id: passwordInput
        anchors.left: passwordGlyph.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        verticalAlignment: TextInput.AlignVCenter
        focus: true
        enabled: !root.context.busy
        color: root.foreground
        selectionColor: root.accent
        selectedTextColor: root.ink
        font.family: root.family
        font.pixelSize: 15
        echoMode: TextInput.Password
        passwordCharacter: "•"
        inputMethodHints: Qt.ImhSensitiveData
        text: root.context.password
        onTextChanged: root.context.password = text
        onAccepted: root.context.submit()
        Keys.onEscapePressed: root.context.testMode ? Qt.quit() : root.context.resetAuth()

        Text {
          anchors.verticalCenter: parent.verticalCenter
          visible: passwordInput.text === ""
          text: root.context.awaitingPrompt ? root.context.promptText : "Password"
          color: root.muted
          font: passwordInput.font
        }

        Connections {
          target: root.context
          function onPasswordChanged() {
            if (passwordInput.text !== root.context.password) passwordInput.text = root.context.password
          }
        }
      }
    }

    Item {
      width: parent.width
      height: sessionRow.height

      Row {
        id: sessionRow
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 10

        Text {
          id: sessionName

          anchors.verticalCenter: parent.verticalCenter
          text: root.context.currentSession ? root.context.currentSession.name : "No session"
          color: root.muted
          font.family: root.family
          font.pixelSize: 11
          font.letterSpacing: 1

          // Switching sessions swaps the name with a quick fade.
          onTextChanged: sessionPulse.restart()

          SequentialAnimation {
            id: sessionPulse
            NumberAnimation {
              target: sessionName
              property: "opacity"
              from: 0.2
              to: 1
              duration: root.motionNormal
              easing.type: Easing.OutCubic
            }
          }
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          visible: root.context.sessions.length > 1
          text: "switch"
          color: sessionMouse.containsMouse ? root.accent : root.muted
          font.family: root.family
          font.pixelSize: 11
          font.letterSpacing: 1

          MouseArea {
            id: sessionMouse
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.context.cycleSession(1)
          }
        }
      }
    }

    Text {
      id: message

      anchors.horizontalCenter: parent.horizontalCenter
      text: root.context.message !== ""
        ? root.context.message
        : (root.context.busy ? "Signing in…" : "Enter to sign in")
      color: root.context.messageIsError ? root.urgent : root.muted
      font.family: root.family
      font.pixelSize: 11
      font.letterSpacing: 1

      Behavior on color {
        ColorAnimation { duration: root.motionFast }
      }

      // Every new message (hint, error, launching) fades back in.
      onTextChanged: messagePulse.restart()

      SequentialAnimation {
        id: messagePulse
        NumberAnimation {
          target: message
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
    function onMessageIsErrorChanged() {
      if (root.context.messageIsError) shake.restart()
    }
  }

  SequentialAnimation {
    id: shake

    NumberAnimation { target: shakeOffset; property: "x"; to: 7; duration: 45 }
    NumberAnimation { target: shakeOffset; property: "x"; to: -7; duration: 60 }
    NumberAnimation { target: shakeOffset; property: "x"; to: 4; duration: 50 }
    NumberAnimation { target: shakeOffset; property: "x"; to: 0; duration: 45 }
  }
}
