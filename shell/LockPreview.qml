import QtQuick
import Quickshell
import Quickshell.Wayland
import "."

// Style the lock without locking yourself out: `numen lock --preview` shows
// the same LockSurface in an ordinary overlay window. Esc closes it.
ShellRoot {
  id: root

  LockContext {
    id: lockContext
    onUnlocked: console.log("Numen lock preview: password accepted")
  }

  PanelWindow {
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    LockSurface {
      anchors.fill: parent
      context: lockContext
    }

    Item {
      anchors.fill: parent
      Keys.onEscapePressed: Qt.quit()
    }
  }
}
