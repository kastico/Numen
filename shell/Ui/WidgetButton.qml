import QtQuick
import qs.Commons
import qs.Commons as Commons

Item {
  id: root
  property var bar: null
  property string text: ""
  property string tooltipText: ""
  property real fixedWidth: -1
  property real fixedHeight: -1
  property real fontSize: Style.font.body
  property string fontFamily: bar && bar.fontFamily ? bar.fontFamily : Style.font.family
  property color foreground: bar && bar.foreground !== undefined ? bar.foreground : Commons.Color.foreground
  property color activeColor: bar && bar.urgent !== undefined ? bar.urgent : Commons.Color.urgent
  property bool active: false
  property bool dimmed: false
  property bool labelVisible: true
  property bool pressable: true
  property bool interactive: true
  property real pressScale: 1
  property bool hasVisualContent: text !== ""
  property bool concealed: false
  property bool keepSpace: false
  property real horizontalMargin: 8.5
  property real verticalPadding: 6
  property real textRotation: 0
  property bool centerFigures: true
  property int pressFeedbackButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
  property real fixedWidthValue: fixedWidth
  readonly property bool vertical: bar ? !!bar.vertical : false
  readonly property bool containsMouse: mouseArea.containsMouse
  readonly property real scaledHorizontalMargin: horizontalMargin
  readonly property real scaledVerticalPadding: verticalPadding
  readonly property real labelWidth: label.visible ? label.implicitWidth : 0
  readonly property bool iconLabel: false
  readonly property real iconPaintedWidth: 0
  readonly property real iconPaintedHeight: 0
  readonly property real iconCenterErrorX: 0
  readonly property real iconCenterErrorY: 0

  signal pressed(int button)
  signal wheelMoved(int delta)

  function triggerPress(button) { root.pressed(button) }
  function hideOwnTooltip() { if (bar && bar.hideTooltip) bar.hideTooltip(root) }

  visible: hasVisualContent || keepSpace
  opacity: !hasVisualContent || concealed ? 0 : (dimmed ? 0.45 : 1)
  implicitWidth: fixedWidth > 0 ? fixedWidth
    : Math.max(16, label.implicitWidth + horizontalMargin * 2)
  implicitHeight: fixedHeight > 0 ? fixedHeight
    : (bar && bar.barSize ? bar.barSize : Style.bar.sizeHorizontal)

  Text {
    id: label
    visible: root.labelVisible
    anchors.centerIn: parent
    text: root.text
    color: root.active ? root.activeColor : root.foreground
    font.family: root.fontFamily
    font.pixelSize: root.fontSize
    renderType: Text.NativeRendering
    rotation: root.textRotation
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    enabled: root.interactive
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: root.pressable ? Qt.PointingHandCursor : Qt.ArrowCursor
    onEntered: if (root.bar && root.bar.showTooltip && root.tooltipText !== "") root.bar.showTooltip(root, root.tooltipText)
    onExited: if (root.bar && root.bar.hideTooltip) root.bar.hideTooltip(root)
    onClicked: function(mouse) { if (root.pressable) root.triggerPress(mouse.button) }
    onWheel: function(wheel) { root.wheelMoved(wheel.angleDelta.y > 0 ? 1 : -1) }
  }
}
