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

  spacing: row.gap

  Repeater {
    model: row.widgets

    WidgetHost {
      Layout.alignment: Qt.AlignVCenter
      // Collapsed widgets keep their RowLayout spacing; cancel it.
      Layout.rightMargin: collapsed ? -row.gap : 0
      ui: row.ui
      notifier: row.notifier
    }
  }
}
