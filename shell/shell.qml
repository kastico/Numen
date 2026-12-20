import QtQuick
import Quickshell
import Quickshell.Io
import "."

ShellRoot {
  id: shell

  property Ui ui: Ui {}
  property Notifier notifier: Notifier {}

  Variants {
    model: Quickshell.screens
    Bar {
      ui: shell.ui
      notifier: shell.notifier
    }
  }

  Launcher {}
  MenuPanel {
    ui: shell.ui
  }
  PopupHost {
    ui: shell.ui
    notifier: shell.notifier
  }

  IpcHandler {
    target: "island"

    function toggle(): void { shell.ui.toggleIsland() }
    function open(): void { shell.ui.islandPinned = true }
    function close(): void { shell.ui.islandPinned = false }
  }
}
