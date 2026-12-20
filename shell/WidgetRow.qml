import QtQuick
import QtQuick.Layouts
import "."

// Renders a list of widget entries from tokens.json. Entries are built-in
// names, QML paths, or extension ids; WidgetHost resolves each one.
RowLayout {
  id: row

  property var widgets: []
  property var ui
  property var notifier
  property int gap: 6

  // Spacing is added as a left margin only by visible widgets, so hidden
  // ones leave no gap at all.
  spacing: 0

  Repeater {
    model: row.widgets

    WidgetHost {
      required property int index
      Layout.alignment: Qt.AlignVCenter
      Layout.leftMargin: index > 0 && !collapsed ? row.gap : 0
      ui: row.ui
      notifier: row.notifier
    }
  }
}
