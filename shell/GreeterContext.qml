import QtQuick
import Quickshell.Io
import Quickshell.Services.Greetd
import "."

// Login state for the Numen greeter: the user, the session to launch and the
// greetd conversation. GreeterSurface only draws; everything that can fail
// or log in lives here.
Item {
  id: root

  readonly property bool testMode: !Greetd.available
  property var users: []
  property var sessions: []
  property string user: ""
  property int sessionIndex: 0
  readonly property var currentSession: root.sessions.length > 0
    ? root.sessions[Math.max(0, Math.min(root.sessionIndex, root.sessions.length - 1))]
    : null

  property string password: ""
  property string message: ""
  property bool messageIsError: false
  property bool busy: false
  property bool awaitingPrompt: false
  property string promptText: ""
  property string pendingPassword: ""
  property int failures: 0
  property bool launching: false

  Component.onCompleted: {
    if (root.testMode) root.say("Test mode: greetd is not running", false)
  }

  function say(text, isError) {
    root.message = text
    root.messageIsError = !!isError
  }

  function clearInput() {
    root.password = ""
    root.busy = false
    root.awaitingPrompt = false
    root.promptText = ""
    root.pendingPassword = ""
  }

  function resetAuth() {
    if (!root.testMode && (root.busy || root.awaitingPrompt)) Greetd.cancelSession()
    root.clearInput()
  }

  function cycleSession(step) {
    if (root.sessions.length < 2 || root.busy) return
    root.sessionIndex = (root.sessionIndex + step + root.sessions.length) % root.sessions.length
  }

  function submit() {
    if (root.busy) return

    if (root.testMode) {
      root.say("Test mode: " + root.user + " → " + (root.currentSession ? root.currentSession.name : "no session"), false)
      root.password = ""
      return
    }

    if (root.awaitingPrompt) {
      root.awaitingPrompt = false
      root.busy = true
      Greetd.respond(root.password)
      root.password = ""
      return
    }

    if (root.user === "") { root.say("Enter a user name", true); return }
    if (!root.currentSession) { root.say("No session installed", true); return }

    root.busy = true
    root.failures = 0
    root.say("", false)
    root.pendingPassword = root.password
    Greetd.createSession(root.user)
  }

  function sessionCommand(session) {
    if (session.type === "x11") return ["startx", "/usr/bin/env", session.exec]
    return [session.exec]
  }

  function sessionEnv(session) {
    var env = ["XDG_SESSION_TYPE=" + session.type, "XDG_SESSION_DESKTOP=" + session.id]
    if (session.desktops !== "") env.push("XDG_CURRENT_DESKTOP=" + session.desktops)
    return env
  }

  Process {
    running: true
    command: ["getent", "passwd"]
    stdout: StdioCollector {
      onStreamFinished: {
        var list = []
        var lines = text.split("\n")
        for (var i = 0; i < lines.length; i++) {
          var fields = lines[i].split(":")
          if (fields.length < 7) continue
          var uid = parseInt(fields[2])
          if (uid < 1000 || uid >= 60000) continue
          if (/(nologin|false)$/.test(fields[6])) continue
          list.push(fields[0])
        }
        root.users = list
        if (root.user === "" && list.length > 0) root.user = list[0]
      }
    }
  }

  Process {
    running: true
    command: [Config.platformDir + "/sessions"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          var data = JSON.parse(text)
          root.sessions = data && data.sessions ? data.sessions : []
        } catch (e) {
          root.sessions = []
        }
      }
    }
  }

  Connections {
    target: Greetd

    function onAuthMessage(text, error, responseRequired, echoResponse) {
      if (error) root.say(text, true)
      if (!responseRequired) return
      if (root.pendingPassword !== "") {
        Greetd.respond(root.pendingPassword)
        root.pendingPassword = ""
      } else {
        root.busy = false
        root.awaitingPrompt = true
        root.promptText = String(text).replace(/:\s*$/, "")
        root.password = ""
      }
    }

    function onAuthFailure(text) {
      root.failures += 1
      root.say(root.failures > 1 ? "Wrong password (" + root.failures + ")" : "Wrong password", true)
      root.clearInput()
    }

    function onError(text) {
      Greetd.cancelSession()
      root.say("Error: " + text, true)
      root.clearInput()
    }

    function onReadyToLaunch() {
      if (!root.currentSession) {
        root.say("No session installed", true)
        root.clearInput()
        return
      }
      root.say("Starting " + root.currentSession.name + "…", false)
      root.launching = true
      launchTimer.start()
    }
  }

  // Give the surface a moment to fade to ink before greetd takes the seat.
  Timer {
    id: launchTimer
    interval: 260
    onTriggered: Greetd.launch(root.sessionCommand(root.currentSession), root.sessionEnv(root.currentSession))
  }
}
