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

  Launcher {
    ui: shell.ui
  }
  Workbench {
    ui: shell.ui
  }
  PopupHost {
    ui: shell.ui
    notifier: shell.notifier
  }
}
