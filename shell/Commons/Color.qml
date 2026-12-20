pragma Singleton
import QtQuick

// Numen palette exposed to legacy extension surfaces. Kept in sync with the
// default red identity; the shell's own widgets still read Config.tokens.
QtObject {
  property color foreground: "#e6dfd1"
  property color background: "#0e1114"
  property color accent: "#f04a32"
  property color urgent: "#e05a3a"
  property color warning: "#c9893f"
  property color muted: "#8b918f"
  property color success: "#56b7a5"

  readonly property QtObject bar: QtObject {
    property color background: "#0e1114"
    property color text: "#e6dfd1"
    property color active: "#f04a32"
  }
  readonly property QtObject popups: QtObject {
    property color background: "#14191d"
    property color text: "#e6dfd1"
    property color border: "#66f04a32"
  }
  readonly property QtObject tooltip: QtObject {
    property color background: "#14191d"
    property color text: "#e6dfd1"
    property color border: "#40e6dfd1"
  }
  readonly property QtObject notifications: QtObject {
    property color background: "#14191d"
    property color text: "#e6dfd1"
    property color border: "#66f04a32"
    property color countdown: "#f04a32"
  }
  readonly property QtObject menu: QtObject {
    property color background: "#14191d"
    property color text: "#e6dfd1"
    property color border: "#40f04a32"
    property color scrim: "#b30e1114"
    property color selectedBackground: "#26f04a32"
    property color selectedText: "#f04a32"
  }
  readonly property QtObject polkit: QtObject {
    property color background: "#14191d"
    property color text: "#e6dfd1"
    property color accent: "#f04a32"
    property color border: "#40f04a32"
  }
  readonly property QtObject lock: QtObject {
    property color background: "#0e1114"
    property color text: "#e6dfd1"
    property color accent: "#f04a32"
  }
}
