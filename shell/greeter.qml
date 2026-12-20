import QtQuick
import Quickshell
import Quickshell.Wayland
import "."

// Numen greeter for greetd: run by platform/greeter-session inside the
// greeter compositor. Outside greetd it starts in test mode, so
// `qs -p shell/greeter.qml` is a safe preview (Esc closes it).
ShellRoot {
  id: root

  GreeterContext {
    id: greeterContext
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: window

      required property ShellScreen modelData
      readonly property bool primary: Quickshell.screens.length > 0
        && modelData.name === Quickshell.screens[0].name

      screen: modelData
      color: "transparent"
      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: window.primary ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
      WlrLayershell.namespace: "numen-greeter"

      GreeterSurface {
        anchors.fill: parent
        context: greeterContext
      }
    }
  }
}
