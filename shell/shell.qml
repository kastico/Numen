import QtQuick
import Quickshell
import "."

ShellRoot {
  Variants {
    model: Quickshell.screens
    Bar {}
  }

  Launcher {}
  Menu {}
}
