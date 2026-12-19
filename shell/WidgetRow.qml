import QtQuick
import QtQuick.Layouts
import "."

// Renders a list of widget names from tokens.json. A name is a file in
// widgets/ ("Clock") unless it contains a slash ("widgets/MyWidget.qml").
RowLayout {
  property var widgets: []
  property int gap: 6
  spacing: gap

  Repeater {
    model: widgets

    Loader {
      required property string modelData
      source: modelData.indexOf("/") >= 0 ? modelData : "widgets/" + modelData + ".qml"
    }
  }
}
