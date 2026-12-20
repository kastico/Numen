import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import ".."
import "../island"
import "../island/agents.js" as Agents

// The center Island. Rendered in its own top-center overlay surface so the
// expanded panel can hang below the 26px bar, like a notch. The bar entry is
// only an anchor: it owns the overlay for its screen.
Item {
  id: root

  property var ui
  property var agents: []
  property bool open: false
  property bool hovered: false
  property double nowMs: Date.now()

  readonly property var islandTokens: Config.tokens.island || ({})
  readonly property int barHeight: Config.value(Config.bar, "height", 26)
  readonly property int wing: Config.value(root.islandTokens, "wing", 46)
  readonly property int wingInset: 9
  readonly property var targetScreen: QsWindow.window ? QsWindow.window.screen : null
  readonly property real screenWidth: root.targetScreen && root.targetScreen.width ? root.targetScreen.width : 1920
  readonly property real screenHeight: root.targetScreen && root.targetScreen.height ? root.targetScreen.height : 1080
  readonly property int panelWidth: Math.max(320, Math.min(Config.value(root.islandTokens, "width", 520), root.screenWidth - 24))
  readonly property int maxHeight: Math.min(Config.value(root.islandTokens, "maxHeight", 420), Math.max(200, root.screenHeight - 48))
  readonly property bool pinned: root.ui ? root.ui.islandPinned : false

  readonly property int cardHeight: Config.value(root.islandTokens, "cardHeight", 78)
  readonly property int cardGap: 8
  readonly property int emptyHeight: 108
  readonly property int chromeHeight: 70
  readonly property int bodyContentHeight: root.agents.length === 0
    ? root.emptyHeight
    : root.agents.length * root.cardHeight + (root.agents.length - 1) * root.cardGap
  readonly property int bodyHeight: Math.min(root.bodyContentHeight, Math.max(60, root.maxHeight - root.chromeHeight))
  readonly property int panelHeight: root.chromeHeight + root.bodyHeight

  readonly property var liveAgents: root.agents.filter(function(a) {
    return a && (a.status === "working" || a.status === "running" || a.status === "attention")
  })
  readonly property bool hasLive: root.liveAgents.length > 0
  readonly property bool hasAttention: root.agents.some(function(a) { return a && a.status === "attention" })
  readonly property var markData: root.pickMarks()
  readonly property var readoutAgent: root.pickReadout()
  readonly property color readoutColor: root.readoutAgent
    ? Agents.info(root.readoutAgent.id, root.readoutAgent.name).tint
    : Config.color("foreground", "#FFFFFF")
  readonly property string readoutText: root.readoutAgent ? root.elapsedText(root.readoutAgent) : ""
  readonly property real clockZone: Math.ceil(clockText.implicitWidth) + 22
  readonly property real compactWidth: root.clockZone + (root.hasLive ? root.wing * 2 : 0)

  implicitWidth: 0
  implicitHeight: 0

  function pickMarks() {
    var seen = ({})
    var out = []
    var unique = 0
    for (var i = 0; i < root.liveAgents.length; i++) {
      var agent = root.liveAgents[i]
      if (seen[agent.id]) continue
      seen[agent.id] = true
      unique++
      if (out.length < 2) out.push(agent)
    }
    return { items: out, extra: Math.max(0, unique - out.length) }
  }

  function pickReadout() {
    if (!root.liveAgents.length) return null
    var best = root.liveAgents[0]
    for (var i = 1; i < root.liveAgents.length; i++) {
      if ((root.liveAgents[i].started || 0) < (best.started || 0)) best = root.liveAgents[i]
    }
    return best
  }

  function elapsedText(agent) {
    if (!agent) return ""
    var started = agent.started ? agent.started * 1000 : (root.nowMs - (agent.elapsed || 0) * 1000)
    return Agents.formatClock((root.nowMs - started) / 1000)
  }

  function togglePin() {
    if (root.ui) root.ui.toggleIsland()
    else root.open = !root.open
  }

  function close() {
    openTimer.stop()
    closeTimer.stop()
    root.open = false
    if (root.ui) root.ui.islandPinned = false
  }

  function focusAgent(agent) {
    if (!agent || !agent.windowPid || agent.windowPid <= 0) return
    Quickshell.execDetached(["hyprctl", "dispatch", "focuswindow", "pid:" + agent.windowPid])
    root.close()
  }

  function setHovered(value) {
    root.hovered = value
    if (value) {
      closeTimer.stop()
      if (!root.open && !root.pinned) openTimer.restart()
    } else {
      openTimer.stop()
      if (root.open && !root.pinned) closeTimer.restart()
    }
  }

  onPinnedChanged: {
    if (root.pinned) {
      root.open = true
      openTimer.stop()
      closeTimer.stop()
      root.nowMs = Date.now()
    } else if (!root.hovered && !closeTimer.running) {
      root.open = false
    }
  }

  onOpenChanged: root.nowMs = Date.now()

  Timer {
    id: openTimer
    interval: Config.value(root.islandTokens, "openDelay", 120)
    onTriggered: root.open = true
  }

  Timer {
    id: closeTimer
    interval: Config.value(root.islandTokens, "closeDelay", 180)
    onTriggered: if (!root.pinned && !root.hovered) root.open = false
  }

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  Process {
    id: agentsProc
    command: [Config.platformDir + "/agents"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          var data = JSON.parse(text)
          if (data && Array.isArray(data.agents)) {
            root.agents = data.agents
            root.nowMs = Date.now()
          }
        } catch (e) {
          console.warn("Numen: invalid agents JSON: " + e)
        }
      }
    }
  }

  Timer {
    id: pollTimer
    interval: (root.open || root.hasLive)
      ? Config.value(root.islandTokens, "pollActive", 2000)
      : Config.value(root.islandTokens, "pollIdle", 5000)
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!agentsProc.running) agentsProc.running = true
  }

  Timer {
    id: tickTimer
    interval: 1000
    repeat: true
    running: root.open || root.hasLive
    onTriggered: root.nowMs = Date.now()
  }

  PanelWindow {
    id: overlay
    screen: root.targetScreen
    anchors.top: true
    anchors.left: true
    anchors.right: true
    implicitHeight: Math.ceil(islandRoot.height)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.open && root.pinned ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { id: maskArea; item: islandRoot }

    Item {
      id: islandRoot
      x: Math.round((overlay.width - width) / 2)
      width: root.open ? root.panelWidth : root.compactWidth
      height: root.open ? root.panelHeight : root.barHeight
      focus: root.open && root.pinned

      Behavior on width { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
      Behavior on height { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
      onXChanged: maskArea.changed()
      onWidthChanged: maskArea.changed()
      onHeightChanged: maskArea.changed()

      Keys.onEscapePressed: function(event) {
        root.close()
        event.accepted = true
      }

      HoverHandler {
        id: hover
        onHoveredChanged: root.setHovered(hover.hovered)
      }

      NotchShape {
        anchors.fill: parent
        fill: Config.color("islandBackground", "#101010")
        stroke: root.hasAttention
          ? Config.color("accent", "#F04A32")
          : (root.open || root.hasLive
            ? Config.color("islandHairline", "#1fffffff")
            : Config.color("border", "#333333"))
        Behavior on stroke { ColorAnimation { duration: 160 } }
      }

      MouseArea {
        id: backgroundClick
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: root.open ? Qt.ArrowCursor : Qt.PointingHandCursor
        onClicked: if (!root.open) root.togglePin()
      }

      // ----- Compact: clock in the middle, agent marks left, readout right -----
      Item {
        id: compactContent
        anchors.fill: parent
        opacity: root.open ? 0 : 1
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 120 } }

        Row {
          anchors.fill: parent
          spacing: 0

          Item {
            width: root.hasLive ? root.wing : 0
            height: parent.height
            clip: true

            Row {
              anchors.left: parent.left
              anchors.leftMargin: root.wingInset
              anchors.verticalCenter: parent.verticalCenter
              spacing: 2

              Repeater {
                model: root.markData.items

                AgentMark {
                  required property var modelData
                  agentId: modelData.id || ""
                  agentName: modelData.name || ""
                  size: 12
                  breathing: modelData.status !== "attention"
                  pulse: modelData.status === "attention"
                }
              }

              Text {
                visible: root.markData.extra > 0
                anchors.verticalCenter: parent.verticalCenter
                text: "+" + root.markData.extra
                color: Config.color("muted", "#9A9A9A")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 9
              }
            }
          }

          Item {
            width: root.clockZone
            height: parent.height

            Text {
              id: clockText
              anchors.centerIn: parent
              text: Qt.formatDateTime(clock.date, Config.value(root.islandTokens, "format", "HH:mm"))
              color: Config.color("foreground", "#FFFFFF")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: Config.value(Config.font, "size", 12)
            }
          }

          Item {
            width: root.hasLive ? root.wing : 0
            height: parent.height
            clip: true

            Text {
              anchors.right: parent.right
              anchors.rightMargin: root.wingInset
              anchors.verticalCenter: parent.verticalCenter
              text: root.readoutText
              color: root.readoutColor
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 11
            }
          }
        }
      }

      // ----- Expanded: header + agent session cards -----
      Item {
        id: expandedContent
        anchors.fill: parent
        clip: true
        opacity: root.open ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 140 } }

        Item {
          id: header
          x: 20
          y: 8
          width: parent.width - 40
          height: 36

          MouseArea {
            id: headerClick
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.togglePin()
          }

          RowLayout {
            anchors.fill: parent
            spacing: 8

            Text {
              text: "Agents"
              color: Config.color("foreground", "#FFFFFF")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 14
              font.bold: true
            }

            Rectangle {
              visible: root.liveAgents.length > 0
              Layout.preferredHeight: 17
              Layout.preferredWidth: activeChip.implicitWidth + 10
              radius: 8.5
              color: Qt.rgba(root.readoutColor.r, root.readoutColor.g, root.readoutColor.b, 0.14)

              Text {
                id: activeChip
                anchors.centerIn: parent
                text: root.liveAgents.length + " active"
                color: root.readoutColor
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 9
                font.bold: true
              }
            }

            Item { Layout.fillWidth: true }

            Text {
              text: root.pinned ? "pinned" : "click to pin"
              color: Config.color("muted", "#9A9A9A")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 10
            }

            Rectangle {
              id: closeButton
              Layout.preferredWidth: 24
              Layout.preferredHeight: 24
              radius: 6
              color: closeMouse.containsMouse ? Config.color("hoverFill", "#14ffffff") : "transparent"
              Behavior on color { ColorAnimation { duration: 100 } }

              Text {
                anchors.centerIn: parent
                text: "×"
                color: closeMouse.containsMouse ? Config.color("foreground", "#FFFFFF") : Config.color("muted", "#9A9A9A")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 15
              }

              MouseArea {
                id: closeMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.close()
              }
            }
          }
        }

        Item {
          id: body
          x: 20
          y: 54
          width: parent.width - 40
          height: root.bodyHeight

          RowLayout {
            visible: root.agents.length === 0
            width: parent.width
            height: root.emptyHeight
            spacing: 14

            Rectangle {
              Layout.preferredWidth: 44
              Layout.preferredHeight: 44
              radius: 14
              color: Config.color("islandTile", "#0dffffff")

              Text {
                anchors.centerIn: parent
                text: "✧"
                color: Config.color("accent", "#F04A32")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 18
              }
            }

            Column {
              Layout.fillWidth: true
              spacing: 4

              Text {
                width: parent.width
                text: "no agents working"
                color: Config.color("foreground", "#FFFFFF")
                elide: Text.ElideRight
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 12
              }

              Text {
                width: parent.width
                text: "running pi, opencode, claude and codex sessions appear here with what they are doing"
                color: Config.color("muted", "#9A9A9A")
                elide: Text.ElideRight
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 10
              }
            }
          }

          Flickable {
            id: flick
            visible: root.agents.length > 0
            anchors.fill: parent
            clip: true
            contentWidth: width
            contentHeight: listColumn.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            interactive: contentHeight > height

            Column {
              id: listColumn
              width: flick.width
              spacing: root.cardGap

              Repeater {
                model: root.agents

                AgentCard {
                  id: cardItem
                  required property var modelData
                  width: listColumn.width
                  height: root.cardHeight
                  agent: cardItem.modelData
                  nowMs: root.nowMs
                  onActivated: root.focusAgent(cardItem.agent)
                }
              }
            }

            Rectangle {
              visible: flick.contentHeight > flick.height
              width: 3
              height: Math.max(18, flick.height * flick.height / flick.contentHeight)
              radius: 1.5
              color: Config.color("islandScroll", "#33ffffff")
              x: flick.width - 5
              y: flick.contentHeight > flick.height
                ? flick.contentY / (flick.contentHeight - flick.height) * (flick.height - height)
                : 0
            }
          }
        }
      }
    }
  }
}
