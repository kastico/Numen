import QtQuick
import Quickshell
import Quickshell.Wayland
import "."

// Numen session lock (ext-session-lock-v1). Run it as its own process with
// `numen lock`, like any other locker, so a crash of the bar shell can never
// leave the session unlocked. hypridle/hyprlock users point lock_cmd at it.
ShellRoot {
  id: root

  LockContext {
    id: context

    onUnlocked: {
      // Unlock before quitting or the compositor shows its own fallback lock.
      lock.locked = false
      Qt.quit()
    }
  }

  WlSessionLock {
    id: lock
    locked: true

    surface: Component {
      WlSessionLockSurface {
        LockSurface {
          anchors.fill: parent
          context: context
        }
      }
    }
  }
}
