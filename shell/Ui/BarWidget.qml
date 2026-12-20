import QtQuick
import qs.Commons

// Base item injected into a bar slot for standalone legacy bar widgets.
Item {
  id: root

  property var bar: null
  property string moduleName: ""
  property var settings: ({})
  property string fixedEdge: "center"
  property bool inTraySection: false
  property bool underFullscreen: false
  property bool popoutSwitchClosing: false

  readonly property bool vertical: bar ? !!bar.vertical : false
  readonly property int barSize: bar && bar.barSize ? bar.barSize : Style.bar.sizeHorizontal

  function setting(name, fallback) {
    var value = settings ? settings[name] : undefined
    return value === undefined || value === null ? fallback : value
  }

  function broadcast(method) {
    var items = bar && typeof bar.moduleWidgets === "function" ? bar.moduleWidgets(moduleName) : [root]
    for (var i = 0; i < items.length; i++)
      if (items[i] && typeof items[i][method] === "function") items[i][method]()
  }

  function closeForPopoutSwitch() { close() }
  function open() {}
  function close() {}
  function toggle() {}
}
