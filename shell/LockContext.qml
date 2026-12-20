import QtQuick
import Quickshell
import Quickshell.Services.Pam

// State shared by every screen's lock surface: one password, one PAM
// conversation, so all monitors stay in sync and only one auth runs.
Item {
  id: root

  signal unlocked()

  property string currentText: ""
  property bool unlockInProgress: false
  property bool showFailure: false
  property string failureText: "Incorrect password"
  property bool succeeded: false

  onCurrentTextChanged: root.showFailure = false

  function tryUnlock() {
    if (root.currentText === "" || root.unlockInProgress) return
    root.unlockInProgress = true
    pam.start()
  }

  PamContext {
    id: pam

    // /etc/pam.d/login is the same stack hyprlock uses; override for a
    // dedicated service (e.g. NUMEN_LOCK_PAM=numen-lock).
    config: Quickshell.env("NUMEN_LOCK_PAM") || "login"
    user: Quickshell.env("USER")

    onPamMessage: {
      if (pam.responseRequired) pam.respond(root.currentText)
    }

    onCompleted: function(result) {
      if (result === PamResult.Success) {
        root.succeeded = true
        root.unlocked()
      } else {
        root.currentText = ""
        root.showFailure = true
      }
      root.unlockInProgress = false
    }

    onError: function(error) {
      root.currentText = ""
      root.failureText = "Lock error: " + PamError.toString(error)
      root.showFailure = true
      root.unlockInProgress = false
    }
  }
}
