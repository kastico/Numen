import QtQuick
import qs.Commons
import qs.Commons as Commons

Item {
  id: root
  property var bar: null
  property bool active: false
  property string activeText: ""
  property string inactiveText: ""
  property string activeTooltipText: ""
  property string inactiveTooltipText: ""
  property color foreground: bar && bar.foreground !== undefined ? bar.foreground : Commons.Color.foreground
  property color activeColor: bar && bar.urgent !== undefined ? bar.urgent : Commons.Color.urgent
  property string fontFamily: bar && bar.fontFamily ? bar.fontFamily : Style.font.family
  property real fontSize: Style.font.body
  signal pressed(int button)
  signal wheelMoved(int delta)
  readonly property bool containsMouse: mouseArea.containsMouse
  implicitWidth: Math.max(18, Math.max(label.implicitWidth, 16) + 10)
  implicitHeight: bar && bar.barSize ? bar.barSize : Style.bar.sizeHorizontal
  Text {
    id: label
    anchors.centerIn: parent
    text: root.active ? root.activeText : root.inactiveText
    color: root.active ? root.activeColor : root.foreground
    font.family: root.fontFamily
    font.pixelSize: root.fontSize
  }
  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    onEntered: if (root.bar && root.bar.showTooltip) root.bar.showTooltip(root, root.active ? root.activeTooltipText : root.inactiveTooltipText)
    onExited: if (root.bar && root.bar.hideTooltip) root.bar.hideTooltip(root)
    onClicked: function(mouse) { root.pressed(mouse.button) }
    onWheel: function(wheel) { root.wheelMoved(wheel.angleDelta.y > 0 ? 1 : -1) }
  }
}
