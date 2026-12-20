import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import ".."
import "../island"
import "../island/agents.js" as Agents
import "../island/widgetMeta.js" as Meta

// The center Island: a compact pill around the clock (music artwork and
// equalizer while playing) that morphs into a panel which visually grows out
// of the bar itself — same bar color, square top join, red accent border.
// Drawn in its own top-layer surface so the morph never resizes the Wayland
// window. Expanded pages: live agents, now-playing music, hosted widgets
// (opening their popup content inline as pages) and Island settings.
Item {
  id: root

  property var ui
  property var notifier
  property var agents: []
  property var lastAgents: null
  property bool open: false
  property bool hovered: false
  property bool dismissed: false
  property string popupAtOpen: ""
  property double nowMs: Date.now()
  property string page: Config.value(Config.tokens.island || ({}), "page", "agents") === "bar"
    ? "settings"
    : Config.value(Config.tokens.island || ({}), "page", "agents")
  property var finishedBadges: []
  property string extension: ""

  readonly property var cfg: Config.tokens.island || ({})
  readonly property int barHeight: Config.value(Config.bar, "height", 26)
  readonly property int pillHeight: Math.max(18, root.barHeight - 4)
  readonly property int pillTop: Math.round((root.barHeight - root.pillHeight) / 2)
  readonly property int pillRadius: Math.round(root.pillHeight / 2)
  readonly property int wing: Config.value(root.cfg, "wing", 46)
  readonly property int wingInset: 9
  readonly property int openDuration: Config.value(root.cfg, "openDuration", 300)
  readonly property int closeDuration: Config.value(root.cfg, "closeDuration", 220)
  readonly property int pageAnimDuration: 220
  readonly property int badgeDuration: Config.value(root.cfg, "badgeDuration", 12000)
  readonly property string badgeMode: Config.value(root.cfg, "badges", "finished")
  readonly property bool musicWings: Config.value(root.cfg, "musicWings", true)
  readonly property bool notifyFinish: Config.value(root.cfg, "notifyFinish", true)
  readonly property bool notifyAttention: Config.value(root.cfg, "notifyAttention", true)
  readonly property int pagePad: 16
  readonly property int headerTop: 10
  readonly property int headerHeight: 30
  readonly property int pageTop: 48
  readonly property int bottomPad: 14
  readonly property int chromeHeight: root.pageTop + root.bottomPad
  readonly property int cardHeight: Config.value(root.cfg, "cardHeight", 78)
  readonly property int cardGap: 8
  readonly property int emptyHeight: 108

  readonly property var targetScreen: QsWindow.window ? QsWindow.window.screen : null
  readonly property real screenWidth: root.targetScreen && root.targetScreen.width ? root.targetScreen.width : 1920
  readonly property real screenHeight: root.targetScreen && root.targetScreen.height ? root.targetScreen.height : 1080
  readonly property int panelWidth: Math.max(320, Math.min(Config.value(root.cfg, "width", 520), root.screenWidth - 24))
  readonly property int maxPanelHeight: Math.max(160, Math.min(Config.value(root.cfg, "maxHeight", 420), root.screenHeight - 48))
  readonly property bool pinned: root.ui ? root.ui.islandPinned : false
  readonly property var islandWidgets: Array.isArray(root.cfg.widgets) ? root.cfg.widgets : []

  // ----- Agents ---------------------------------------------------------------
  readonly property var liveAgents: root.agents.filter(function(a) {
    return a && (a.status === "working" || a.status === "running" || a.status === "attention")
  })
  readonly property bool hasLive: root.liveAgents.length > 0
  readonly property bool hasAttention: root.agents.some(function(a) { return a && a.status === "attention" })
  readonly property var badgeAgents: root.collectBadges()
  readonly property var shownBadges: root.badgeAgents.slice(0, 3)
  readonly property int extraBadges: Math.max(0, root.badgeAgents.length - 3)
  readonly property bool hasBadges: root.badgeAgents.length > 0

  // ----- Music ----------------------------------------------------------------
  readonly property var mprisPlayers: Mpris.players && Mpris.players.values ? Mpris.players.values : []
  readonly property var activePlayer: root.pickPlayer()
  readonly property bool nowPlaying: root.activePlayer !== null && root.activePlayer.isPlaying
  readonly property bool showMusic: root.musicWings && root.nowPlaying
  readonly property string nowArt: root.activePlayer && root.activePlayer.trackArtUrl ? root.activePlayer.trackArtUrl : ""
  readonly property string trackTitle: root.activePlayer && root.activePlayer.trackTitle ? root.activePlayer.trackTitle : "now playing"
  readonly property string musicStyle: Config.value(root.cfg, "musicStyle", "art")

  // ----- Pages ----------------------------------------------------------------
  readonly property int agentsHeight: root.agents.length === 0
    ? root.emptyHeight
    : root.agents.length * root.cardHeight + (root.agents.length - 1) * root.cardGap
  readonly property int musicHeight: root.activePlayer ? 128 : 96
  readonly property int pageTarget: root.extension !== ""
    ? extensionPage.contentHeight
    : (root.page === "music"
      ? root.musicHeight
      : (root.page === "settings"
        ? settingsPage.contentHeight
        : (root.page === "tools" ? toolsPage.contentHeight : root.agentsHeight)))
  readonly property int pageHeight: Math.min(root.pageTarget, Math.max(48, root.maxPanelHeight - root.chromeHeight))

  // Smooth height for page switches and when sessions appear/disappear.
  property real panelTarget: root.chromeHeight + root.pageHeight
  property real panelHeight: root.panelTarget
  Behavior on panelHeight {
    NumberAnimation { duration: root.pageAnimDuration; easing.type: Easing.OutCubic }
  }

  // ----- Morph ----------------------------------------------------------------
  property real reveal: root.open ? 1 : 0
  Behavior on reveal {
    NumberAnimation {
      duration: root.open ? root.openDuration : root.closeDuration
      easing.type: root.open ? Easing.OutQuint : Easing.InOutCubic
    }
  }

  readonly property real clockZone: Math.ceil(clockText.implicitWidth) + 24
  readonly property bool hasWings: root.showMusic || root.hasBadges
  readonly property real badgesWidth: root.shownBadges.length * 10
    + Math.max(0, root.shownBadges.length - 1) * 2
    + (root.extraBadges > 0 ? (root.shownBadges.length > 0 ? 2 : 0) + 12 : 0)
  readonly property real rightContentWidth: {
    var content = 0
    if (root.hasBadges) content += root.badgesWidth
    if (root.showMusic) content += (content > 0 ? 5 : 0) + 10
    return content
  }
  readonly property bool titleMode: root.showMusic && root.musicStyle === "title"
  readonly property real leftWingWidth: root.showMusic && !root.titleMode ? 34 : 0
  readonly property real rightWingWidth: !root.titleMode && (root.hasBadges || root.showMusic) ? 9 + root.rightContentWidth + 3 : 0
  readonly property real titleMaxWidth: Config.value(root.cfg, "titleWidth", 180)
  readonly property real titleTextWidth: Math.max(24, Math.min(Math.ceil(titleMetrics.advanceWidth), root.titleMaxWidth))
  readonly property real titleClockWidth: Math.max(28, Math.ceil(titleClock.implicitWidth))
  readonly property real titleContentWidth: 10 + 5 + root.titleTextWidth + 5 + root.titleClockWidth
    + (root.hasBadges ? 5 + root.badgesWidth : 0) + 5 + 10
  readonly property real compactTarget: root.titleMode
    ? 28 + root.titleContentWidth
    : root.leftWingWidth + root.clockZone + root.rightWingWidth
  property real compactWidth: root.compactTarget
  Behavior on compactWidth {
    NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
  }
  readonly property real canvasWidth: overlay.width > 0 ? overlay.width : root.screenWidth
  readonly property real compactX: root.titleMode
    ? Math.round((root.canvasWidth - root.compactWidth) / 2)
    : Math.round(root.canvasWidth / 2 - root.leftWingWidth - root.clockZone / 2)
  readonly property real expandedX: Math.round((root.canvasWidth - root.panelWidth) / 2)

  function mix(a, b) { return a + (b - a) * root.reveal }
  function parseHexColor(value, fallback) {
    var text = String(value || "").replace("#", "")
    if (text.length === 6) text = "ff" + text
    if (text.length !== 8 || !/^[0-9a-fA-F]{8}$/.test(text)) return fallback
    return {
      a: parseInt(text.substr(0, 2), 16) / 255,
      r: parseInt(text.substr(2, 2), 16) / 255,
      g: parseInt(text.substr(4, 2), 16) / 255,
      b: parseInt(text.substr(6, 2), 16) / 255
    }
  }
  function mixColor(a, b, t) {
    return Qt.rgba(
      a.r + (b.r - a.r) * t,
      a.g + (b.g - a.g) * t,
      a.b + (b.b - a.b) * t,
      a.a + (b.a - a.a) * t
    )
  }
  readonly property real islandWidth: root.mix(root.compactWidth, root.panelWidth)
  readonly property real islandHeight: root.mix(root.pillHeight, root.panelHeight)
  readonly property real islandY: root.mix(root.pillTop, 0)
  // Square top join into the bar when expanded, rounded pill when compact.
  readonly property real topCorner: root.mix(root.pillRadius, 0)
  readonly property real bottomCorner: root.mix(root.pillRadius, Math.min(28, root.panelHeight * 0.34))
  readonly property var islandColor: root.parseHexColor(Config.color("islandBackground", "#101010"), { a: 1, r: 0.063, g: 0.063, b: 0.063 })
  readonly property var barColor: root.parseHexColor(Config.color("barBackground", "#191919"), { a: 1, r: 0.098, g: 0.098, b: 0.098 })
  readonly property color shapeFill: root.mixColor(root.islandColor, root.barColor, root.reveal)
  readonly property color strokeActive: root.open || root.hasLive || root.showMusic || root.hasAttention || root.hasBadges
  readonly property color shapeStroke: root.strokeActive
    ? Config.color("accent", "#f04a32")
    : Config.color("border", "#333333")
  readonly property real compactOpacity: Math.max(0, 1 - root.reveal * 2.4)
  readonly property real expandedOpacity: Math.max(0, Math.min(1, (root.reveal - 0.3) / 0.5))

  implicitWidth: 0
  implicitHeight: 0

  function collectBadges() {
    var out = []
    var seen = ({})
    function push(agent, status) {
      var id = String(agent.id || "")
      if (seen[id]) return
      seen[id] = true
      out.push({ id: id, name: agent.name || "", status: status })
    }
    if (root.badgeMode === "off") return out
    if (root.badgeMode === "running") {
      for (var r = 0; r < root.liveAgents.length; r++) {
        push(root.liveAgents[r], root.liveAgents[r].status)
      }
      return out
    }
    // Default "finished": badges only when an agent needs input or has just finished.
    if (root.notifyAttention) {
      for (var i = 0; i < root.agents.length; i++) {
        if (root.agents[i] && root.agents[i].status === "attention") {
          push(root.agents[i], "attention")
        }
      }
    }
    if (root.notifyFinish) {
      for (var j = 0; j < root.finishedBadges.length; j++) {
        push({ id: root.finishedBadges[j].id, name: root.finishedBadges[j].name }, "finished")
      }
    }
    return out
  }

  function pickPlayer() {
    var list = root.mprisPlayers
    if (!list || !list.length) return null
    var best = null
    var score = -1
    for (var i = 0; i < list.length; i++) {
      var p = list[i]
      if (!p) continue
      var s = (p.isPlaying ? 4 : 0) + ((p.trackTitle || "") !== "" ? 2 : 0) + (p.canControl ? 1 : 0)
      if (s > score) { score = s; best = p }
    }
    return best
  }

  // ----- Agent events -> compact finished badges ------------------------------
  function agentKey(a) { return String(a.id || "") + ":" + String(a.pid || a.started || "") }
  function isActiveStatus(s) { return s === "working" || s === "running" || s === "attention" }
  function isFinishedStatus(s) { return s === "done" || s === "idle" }

  function addFinishedBadge(agent) {
    if (!root.notifyFinish || root.badgeMode === "off") return
    var id = String(agent.id || "")
    var kept = []
    for (var i = 0; i < root.finishedBadges.length; i++) {
      if (root.finishedBadges[i].id !== id) kept.push(root.finishedBadges[i])
    }
    kept.push({ id: id, name: agent.name || "", at: Date.now() })
    root.finishedBadges = kept
  }

  function detectEvents(prev, next) {
    if (prev === null) return
    var oldByKey = {}
    for (var i = 0; i < prev.length; i++) oldByKey[root.agentKey(prev[i])] = prev[i]
    var seen = {}
    for (var j = 0; j < next.length; j++) {
      var fresh = next[j]
      var key = root.agentKey(fresh)
      seen[key] = true
      var old = oldByKey[key]
      if (old && root.isFinishedStatus(fresh.status) && root.isActiveStatus(old.status)) {
        root.addFinishedBadge(fresh)
      }
    }
    for (var k = 0; k < prev.length; k++) {
      var gone = prev[k]
      if (!seen[root.agentKey(gone)] && root.isActiveStatus(gone.status)) {
        root.addFinishedBadge(gone)
      }
    }
  }

  function togglePin() {
    root.dismissed = false
    if (root.ui) root.ui.toggleIsland()
    else root.open = !root.open
  }

  function close() {
    openTimer.stop()
    closeTimer.stop()
    root.open = false
    root.extension = ""
    root.dismissed = true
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
      root.dismissed = false
      closeTimer.stop()
      if (!root.open && !root.pinned) openTimer.restart()
    } else {
      openTimer.stop()
      root.dismissed = false
      if (root.open && !root.pinned) closeTimer.restart()
    }
  }

  onPinnedChanged: {
    if (root.pinned) {
      root.dismissed = false
      openTimer.stop()
      closeTimer.stop()
      root.open = true
      root.nowMs = Date.now()
    } else if (!root.hovered) {
      root.open = false
    }
  }

  onOpenChanged: {
    root.nowMs = Date.now()
    root.popupAtOpen = root.ui ? root.ui.popup : ""
    if (!root.open) root.extension = ""
  }

  // If a popup opens while the Island is expanded (for example from a bar
  // widget), fold the Island away so the popup is not covered by the panel.
  Timer {
    interval: 120
    repeat: true
    running: root.open && !!root.ui
    onTriggered: {
      var current = root.ui ? root.ui.popup : ""
      if (current !== "" && current !== root.popupAtOpen) root.close()
    }
  }

  Timer {
    id: openTimer
    interval: Config.value(root.cfg, "openDelay", 120)
    onTriggered: if (!root.dismissed) root.open = true
  }

  Timer {
    id: closeTimer
    interval: Config.value(root.cfg, "closeDelay", 180)
    onTriggered: if (!root.pinned && !root.hovered) root.open = false
  }

  Timer {
    interval: 500
    repeat: true
    running: root.finishedBadges.length > 0
    onTriggered: {
      var cutoff = Date.now() - root.badgeDuration
      var kept = root.finishedBadges.filter(function(b) { return b.at >= cutoff })
      if (kept.length !== root.finishedBadges.length) root.finishedBadges = kept
    }
  }

  TextMetrics {
    id: titleMetrics
    font.family: Config.value(Config.font, "family", "monospace")
    font.pixelSize: 10
    text: root.trackTitle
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
            root.detectEvents(root.lastAgents, data.agents)
            root.lastAgents = data.agents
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
      ? Config.value(root.cfg, "pollActive", 2000)
      : Config.value(root.cfg, "pollIdle", 5000)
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
    implicitHeight: root.maxPanelHeight + 12
    color: "transparent"
    focusable: root.open && root.pinned
    exclusionMode: ExclusionMode.Ignore
    // Same layer as the bar: the expanded panel is part of the bar, below
    // popups, menus and notifications instead of floating over everything.
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: root.open && root.pinned ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    mask: Region { id: maskArea; item: islandRoot }

    Item {
      id: islandRoot
      x: Math.round(root.mix(root.compactX, root.expandedX, root.reveal))
      y: root.islandY
      width: root.islandWidth
      height: root.islandHeight
      clip: true
      focus: root.open && root.pinned

      Component.onCompleted: maskArea.changed()
      onXChanged: maskArea.changed()
      onYChanged: maskArea.changed()
      onWidthChanged: maskArea.changed()
      onHeightChanged: maskArea.changed()

      Keys.onEscapePressed: function(event) {
        if (root.extension !== "") root.extension = ""
        else root.close()
        event.accepted = true
      }

      HoverHandler {
        id: hover
        onHoveredChanged: root.setHovered(hover.hovered)
      }

      NotchShape {
        anchors.fill: parent
        fill: root.shapeFill
        topRadius: root.topCorner
        bottomRadius: root.bottomCorner
        stroke: root.shapeStroke
        Behavior on stroke { ColorAnimation { duration: 160 } }
      }

      MouseArea {
        id: backgroundClick
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: root.open ? Qt.ArrowCursor : Qt.PointingHandCursor
        onClicked: if (!root.open) root.togglePin()
      }

      // ----- Compact pill: clock in the middle, music or badges in the wings -----
      Item {
        id: compactContent
        x: 0
        y: 0
        width: parent.width
        height: root.pillHeight
        opacity: root.compactOpacity
        visible: opacity > 0.01

        // Art-cover / plain-badge layout: clock stays centered.
        Row {
          visible: !root.titleMode
          anchors.fill: parent
          spacing: 0

          // Left wing: album artwork while music plays.
          Item {
            width: root.leftWingWidth
            height: parent.height
            clip: true

            Rectangle {
              visible: root.showMusic && !root.titleMode
              anchors.left: parent.left
              anchors.leftMargin: 12
              anchors.verticalCenter: parent.verticalCenter
              width: 18
              height: 18
              radius: 6
              color: Config.color("islandTile", "#0dffffff")
              border.width: 1
              border.color: Config.color("islandHairlineStrong", "#33ffffff")
              clip: true

              SequentialAnimation on scale {
                running: root.showMusic && !root.titleMode && root.reveal < 0.4
                loops: Animation.Infinite
                NumberAnimation { from: 1.0; to: 1.04; duration: 1100; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.04; to: 1.0; duration: 1100; easing.type: Easing.InOutSine }
              }

              Text {
                anchors.centerIn: parent
                visible: !compactArt.status || compactArt.status !== Image.Ready
                text: "♪"
                color: Config.color("accent", "#f04a32")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 11
              }

              Image {
                id: compactArt
                anchors.fill: parent
                source: root.showMusic && !root.titleMode ? root.nowArt : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                sourceSize.width: 36
                sourceSize.height: 36
              }
            }
          }

          Item {
            width: root.clockZone
            height: parent.height

            Text {
              id: clockText
              anchors.centerIn: parent
              text: Qt.formatDateTime(clock.date, Config.value(root.cfg, "format", "HH:mm"))
              color: Config.color("foreground", "#ffffff")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: Config.value(Config.font, "size", 12)
            }
          }

          // Right wing: all badges + equalizer bars while playing.
          Item {
            width: root.rightWingWidth
            height: parent.height
            clip: true

            Row {
              visible: root.hasBadges || root.showMusic
              anchors.right: parent.right
              anchors.rightMargin: 9
              anchors.verticalCenter: parent.verticalCenter
              spacing: 5

              Row {
                visible: root.hasBadges
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Repeater {
                  model: root.shownBadges

                  AgentBadge {
                    required property var modelData
                    agentId: modelData.id
                    agentName: modelData.name
                    size: 10
                    breathing: modelData.status === "working" || modelData.status === "running"
                    attention: modelData.status === "attention"
                  }
                }

                Text {
                  visible: root.extraBadges > 0
                  anchors.verticalCenter: parent.verticalCenter
                  text: "+" + root.extraBadges
                  color: Config.color("muted", "#9a9a9a")
                  font.family: Config.value(Config.font, "family", "monospace")
                  font.pixelSize: 9
                }
              }

              EqBars {
                visible: root.showMusic
                anchors.verticalCenter: parent.verticalCenter
                moving: root.showMusic && root.reveal < 0.4
              }
            }
          }
        }

        // Song-name layout: a balanced, centered media pill with a static
        // ellipsized title and a left-to-right accent shine sweep while playing.
        Row {
          visible: root.titleMode
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.verticalCenter: parent.verticalCenter
          spacing: 5

          Item {
            width: 10
            height: parent.height

            Text {
              anchors.centerIn: parent
              text: "♪"
              color: Config.color("accent", "#f04a32")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 11

              SequentialAnimation on opacity {
                running: root.titleMode && root.nowPlaying
                loops: Animation.Infinite
                NumberAnimation { from: 1.0; to: 0.45; duration: 750; easing.type: Easing.InOutSine }
                NumberAnimation { from: 0.45; to: 1.0; duration: 750; easing.type: Easing.InOutSine }
              }
            }
          }

          Item {
            id: titleBox
            width: root.titleTextWidth
            height: parent.height
            clip: true

            Text {
              id: titleBase
              anchors.verticalCenter: parent.verticalCenter
              width: parent.width
              text: root.trackTitle
              elide: Text.ElideRight
              color: Config.color("foreground", "#ffffff")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 10
            }

            Rectangle {
              id: shineClip
              x: -28
              y: 0
              width: 28
              height: parent.height
              color: "transparent"
              clip: true
              visible: root.nowPlaying

              Text {
                x: -shineClip.x
                anchors.verticalCenter: parent.verticalCenter
                width: titleBox.width
                text: root.trackTitle
                elide: Text.ElideRight
                color: Config.color("accent", "#f04a32")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 10
              }

              SequentialAnimation on x {
                running: root.nowPlaying
                loops: Animation.Infinite
                NumberAnimation {
                  from: -shineClip.width
                  to: titleBox.width
                  duration: Math.max(1500, titleBox.width * 14)
                  easing.type: Easing.InOutSine
                }
                PauseAnimation { duration: 550 }
              }
            }
          }

          Text {
            id: titleClock
            width: root.titleClockWidth
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDateTime(clock.date, Config.value(root.cfg, "format", "HH:mm"))
            color: Config.color("foreground", "#ffffff")
            font.family: Config.value(Config.font, "family", "monospace")
            font.pixelSize: 11
            anchors.verticalCenter: parent.verticalCenter
          }

          Row {
            visible: root.hasBadges
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Repeater {
              model: root.shownBadges

              AgentBadge {
                required property var modelData
                agentId: modelData.id
                agentName: modelData.name
                size: 10
                breathing: modelData.status === "working" || modelData.status === "running"
                attention: modelData.status === "attention"
              }
            }

            Text {
              visible: root.extraBadges > 0
              anchors.verticalCenter: parent.verticalCenter
              text: "+" + root.extraBadges
              color: Config.color("muted", "#9a9a9a")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 9
            }
          }

          EqBars {
            anchors.verticalCenter: parent.verticalCenter
            moving: root.titleMode && root.reveal < 0.4
          }
        }
      }

      // ----- Expanded panel: tabs, page body -----
      Item {
        id: expandedContent
        x: (parent.width - root.panelWidth) / 2
        y: 0
        width: root.panelWidth
        height: root.islandHeight
        opacity: root.expandedOpacity
        visible: opacity > 0.01

        Item {
          id: header
          x: root.pagePad
          y: root.headerTop
          width: root.panelWidth - root.pagePad * 2
          height: root.headerHeight

          Row {
            visible: root.extension === ""
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Repeater {
              model: [
                { id: "agents", label: "Agents" },
                { id: "music", label: "Music" },
                { id: "tools", label: "Tools" },
                { id: "settings", label: "Settings" }
              ]

              Rectangle {
                id: tab
                required property var modelData
                readonly property bool selected: root.page === tab.modelData.id
                width: tabLabel.implicitWidth + 20
                height: 26
                radius: 8
                color: tab.selected
                  ? Config.color("islandSurfaceHover", "#1affffff")
                  : (tabMouse.containsMouse ? Config.color("islandSurface", "#12ffffff") : "transparent")
                Behavior on color { ColorAnimation { duration: 140 } }

                Text {
                  id: tabLabel
                  anchors.centerIn: parent
                  text: tab.modelData.label
                  color: tab.selected ? Config.color("foreground", "#ffffff") : Config.color("muted", "#9a9a9a")
                  font.family: Config.value(Config.font, "family", "monospace")
                  font.pixelSize: 10
                  font.bold: tab.selected
                }

                MouseArea {
                  id: tabMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.page = tab.modelData.id
                }
              }
            }
          }

          Row {
            visible: root.extension !== ""
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Rectangle {
              width: 24
              height: 24
              radius: 8
              color: backMouse.containsMouse
                ? Config.color("islandSurfaceHover", "#1affffff")
                : Config.color("islandSurface", "#12ffffff")
              Behavior on color { ColorAnimation { duration: 120 } }

              Text {
                anchors.centerIn: parent
                text: "‹"
                color: Config.color("foreground", "#ffffff")
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 16
              }

              MouseArea {
                id: backMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.extension = ""
              }
            }

            Text {
              anchors.verticalCenter: parent.verticalCenter
              text: "Tools"
              color: Config.color("muted", "#9a9a9a")
              font.family: Config.value(Config.font, "family", "monospace")
              font.pixelSize: 11
              font.bold: true
            }
          }

          Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Rectangle {
              id: pinButton
              readonly property color pinAccentColor: Config.color("accent", "#f04a32")
              width: pinLabel.implicitWidth + 16
              height: 24
              radius: 8
              color: root.pinned
                ? Qt.rgba(pinAccentColor.r, pinAccentColor.g, pinAccentColor.b, 0.18)
                : (pinMouse.containsMouse ? Config.color("islandSurface", "#12ffffff") : "transparent")
              Behavior on color { ColorAnimation { duration: 140 } }

              Text {
                id: pinLabel
                anchors.centerIn: parent
                text: root.pinned ? "pinned" : "pin"
                color: root.pinned
                  ? Config.color("accent", "#f04a32")
                  : (pinMouse.containsMouse ? Config.color("foreground", "#ffffff") : Config.color("muted", "#9a9a9a"))
                font.family: Config.value(Config.font, "family", "monospace")
                font.pixelSize: 9
                font.bold: root.pinned
              }

              MouseArea {
                id: pinMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.togglePin()
              }
            }

            Rectangle {
              id: closeButton
              width: 24
              height: 24
              radius: 8
              color: closeMouse.containsMouse ? Config.color("islandSurface", "#12ffffff") : "transparent"
              Behavior on color { ColorAnimation { duration: 140 } }

              Text {
                anchors.centerIn: parent
                text: "×"
                color: closeMouse.containsMouse ? Config.color("foreground", "#ffffff") : Config.color("muted", "#9a9a9a")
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
          x: root.pagePad
          y: root.pageTop
          width: root.panelWidth - root.pagePad * 2
          height: root.pageHeight

          // ----- Agents -----
          Item {
            anchors.fill: parent
            visible: root.extension === "" && root.page === "agents"

            RowLayout {
              visible: root.agents.length === 0
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              height: Math.min(root.emptyHeight, parent.height)
              spacing: 14

              Rectangle {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 44
                radius: 14
                color: Config.color("islandTile", "#0dffffff")

                Text {
                  anchors.centerIn: parent
                  text: "✧"
                  color: Config.color("accent", "#f04a32")
                  font.family: Config.value(Config.font, "family", "monospace")
                  font.pixelSize: 18
                }
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                  Layout.fillWidth: true
                  text: "no agents working"
                  color: Config.color("foreground", "#ffffff")
                  elide: Text.ElideRight
                  font.family: Config.value(Config.font, "family", "monospace")
                  font.pixelSize: 12
                }

                Text {
                  Layout.fillWidth: true
                  text: "running pi, opencode, claude and codex sessions show up here"
                  color: Config.color("muted", "#9a9a9a")
                  elide: Text.ElideRight
                  font.family: Config.value(Config.font, "family", "monospace")
                  font.pixelSize: 10
                }
              }
            }

            Flickable {
              id: agentFlick
              visible: root.agents.length > 0
              anchors.fill: parent
              clip: true
              contentWidth: width
              contentHeight: agentColumn.implicitHeight
              boundsBehavior: Flickable.StopAtBounds
              flickableDirection: Flickable.VerticalFlick
              interactive: contentHeight > height

              Column {
                id: agentColumn
                width: agentFlick.width - 8
                spacing: root.cardGap

                Repeater {
                  model: root.agents

                  AgentCard {
                    id: cardItem
                    required property var modelData
                    width: agentColumn.width
                    height: root.cardHeight
                    agent: cardItem.modelData
                    nowMs: root.nowMs
                    onActivated: root.focusAgent(cardItem.agent)
                  }
                }
              }

              Rectangle {
                visible: agentFlick.contentHeight > agentFlick.height
                width: 3
                height: Math.max(18, agentFlick.height * agentFlick.height / agentFlick.contentHeight)
                radius: 1.5
                color: Config.color("islandScroll", "#33ffffff")
                x: agentFlick.width - 3
                y: agentFlick.contentHeight > agentFlick.height
                  ? agentFlick.contentY / (agentFlick.contentHeight - agentFlick.height) * (agentFlick.height - height)
                  : 0
              }
            }
          }

          // ----- Music -----
          MusicPage {
            anchors.fill: parent
            visible: root.extension === "" && root.page === "music"
            player: root.activePlayer
          }

          // ----- Tools: live widgets hosted by the Island -----
          ToolsPage {
            id: toolsPage
            anchors.fill: parent
            visible: root.extension === "" && root.page === "tools"
            widgets: root.islandWidgets
            ui: root.ui
            notifier: root.notifier
            onOpenWidget: function(id) { root.extension = id }
          }

          // ----- Island settings (badges, alerts, widgets shown in island) -----
          SettingsPage {
            id: settingsPage
            anchors.fill: parent
            visible: root.extension === "" && root.page === "settings"
            widgets: root.islandWidgets
            ui: root.ui
            notifier: root.notifier
          }

          // ----- Embedded widget content (former popup) as an Island page -----
          ExtensionPage {
            id: extensionPage
            anchors.fill: parent
            visible: root.extension !== ""
            widgetId: root.extension
            ui: root.ui
            notifier: root.notifier
          }
        }
      }
    }
  }
}
