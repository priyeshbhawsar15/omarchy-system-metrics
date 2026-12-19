import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.Commons as Commons

// Glass System card, at the foot of the left column of the DP-4 widget grid
// (photo frame, Weather, System). The grid uses plain pixels so neighbouring
// widgets keep exact 16px gaps.
PanelWindow {
  id: metricsWindow

  property var pluginService: null

  readonly property bool isPinned: pluginService ? pluginService.isPinned : false
  readonly property bool autohideEnabled: pluginService ? pluginService.autohideEnabled : false
  property bool isHovered: false
  readonly property bool isRevealed: !autohideEnabled || isHovered
  readonly property var m: pluginService && pluginService.metrics ? pluginService.metrics : null

  readonly property int cardWidth: 390
  readonly property int edgeRevealSize: 14
  readonly property int horizontalInset: 16
  readonly property int gridTop: 741

  Glass { id: g }

  // Usage at or above 90% and temperatures at or above 90°C read as warnings.
  function tone(value, limit) { return Number(value) >= limit ? g.warning : g.accent }
  function textTone(value, limit) { return Number(value) >= limit ? g.warning : g.fg }

  anchors {
    top: true
    left: true
  }

  margins {
    top: gridTop
    left: 0
  }

  implicitWidth: cardWidth + horizontalInset
  implicitHeight: hudFrame.implicitHeight
  color: "transparent"

  WlrLayershell.namespace: "omarchy-system-metrics-hud"
  StayClickable { id: stay }
  WlrLayershell.layer: isPinned ? WlrLayer.Overlay : stay.hopping ? WlrLayer.Background : WlrLayer.Bottom
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  mask: Region {
    x: 0
    y: 0
    width: metricsWindow.isRevealed ? metricsWindow.width : metricsWindow.edgeRevealSize
    height: metricsWindow.height
  }

  Timer {
    id: autoHideTimer
    interval: 700
    onTriggered: {
      if (metricsWindow.autohideEnabled && !cardHover.hovered && !edgeHoverArea.containsMouse) {
        metricsWindow.isHovered = false
      }
    }
  }

  function requestShow() {
    autoHideTimer.stop()
    metricsWindow.isHovered = true
  }

  function requestHide() {
    if (metricsWindow.autohideEnabled) autoHideTimer.restart()
  }

  MouseArea {
    id: edgeHoverArea
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    width: metricsWindow.edgeRevealSize
    hoverEnabled: true
    acceptedButtons: Qt.NoButton
    z: 100
    onEntered: metricsWindow.requestShow()
    onExited: metricsWindow.requestHide()
  }

  component MetricRow: Rectangle {
    id: row
    property string glyph
    property string label
    property string value
    property color valueColor: g.fg
    property var points: []
    property real maxVal: 100
    property color lineColor: g.accent
    Layout.fillWidth: true
    implicitHeight: rowCol.implicitHeight + 20
    radius: g.panelRadius
    color: g.panel
    border.width: 1
    border.color: g.panelBorder
    ColumnLayout {
      id: rowCol
      x: 12; y: 10
      width: parent.width - 24
      spacing: 6
      RowLayout {
        Layout.fillWidth: true
        spacing: 8
        Txt { text: row.glyph; color: g.accent; font.pixelSize: g.body }
        Txt { text: row.label; font.pixelSize: g.small; font.weight: Font.DemiBold }
        Item { Layout.fillWidth: true }
        Txt { text: row.value; color: row.valueColor; font.pixelSize: g.small; font.weight: Font.DemiBold }
      }
      SparklineGraph {
        Layout.fillWidth: true
        implicitHeight: 30
        lineColor: row.lineColor
        maxVal: row.maxVal
        points: row.points
      }
    }
  }

  Rectangle {
    id: hudFrame
    width: metricsWindow.cardWidth
    implicitHeight: mainCol.implicitHeight + 2 * g.pad
    anchors.top: parent.top
    x: metricsWindow.isRevealed ? metricsWindow.horizontalInset : (metricsWindow.edgeRevealSize - metricsWindow.cardWidth)
    radius: g.radius
    color: g.card
    border.width: 1
    border.color: g.cardBorder

    Behavior on x {
      NumberAnimation { duration: g.duration(320); easing.type: Easing.OutCubic }
    }

    // A HoverHandler keeps the card open while the pointer is on its buttons.
    HoverHandler {
      id: cardHover
      onHoveredChanged: hovered ? metricsWindow.requestShow() : metricsWindow.requestHide()
    }

    ColumnLayout {
      id: mainCol
      x: g.pad; y: g.pad
      width: parent.width - 2 * g.pad
      spacing: 12

      RowLayout {
        Layout.fillWidth: true
        spacing: 8
        Rectangle {
          Layout.preferredWidth: 34; Layout.preferredHeight: 34
          radius: 17
          color: g.accentSoft
          Txt { anchors.centerIn: parent; text: "󰍛"; font.pixelSize: 17; color: g.accent }
        }
        ColumnLayout {
          Layout.fillWidth: true
          spacing: 0
          Txt { Layout.fillWidth: true; text: "System"; font.pixelSize: g.title; font.weight: Font.Bold }
          Txt { Layout.fillWidth: true; text: metricsWindow.m ? "Live" : "Reading…"; font.pixelSize: g.caption; color: g.quiet }
        }
        IconButton {
          icon: metricsWindow.autohideEnabled ? "󰘖" : "󱊒"
          checked: metricsWindow.autohideEnabled
          tip: "Auto-hide at the left edge"
          onClicked: if (metricsWindow.pluginService) metricsWindow.pluginService.toggleAutohide()
        }
        IconButton {
          icon: metricsWindow.isPinned ? "󰐃" : "󰤱"
          checked: metricsWindow.isPinned
          tip: "Pin above applications"
          onClicked: if (metricsWindow.pluginService) metricsWindow.pluginService.togglePin()
        }
      }

      // Memory: system RAM and graphics memory as rings.
      Rectangle {
        Layout.fillWidth: true
        implicitHeight: rings.implicitHeight + 24
        radius: g.panelRadius
        color: g.panel
        border.width: 1
        border.color: g.panelBorder
        RowLayout {
          id: rings
          x: 12; y: 12
          width: parent.width - 24
          spacing: 0
          ProgressRing {
            Layout.fillWidth: true
            title: "Memory"
            percent: metricsWindow.m ? Number(metricsWindow.m.ram.percent || 0) : 0
            detail: metricsWindow.m ? String(metricsWindow.m.ram.detail || "") : ""
            ringColor: metricsWindow.tone(percent, 90)
          }
          ProgressRing {
            Layout.fillWidth: true
            title: "Graphics memory"
            percent: metricsWindow.m ? Number(metricsWindow.m.vram.percent || 0) : 0
            detail: metricsWindow.m ? String(metricsWindow.m.vram.detail || "") : ""
            ringColor: metricsWindow.tone(percent, 90)
          }
        }
      }

      MetricRow {
        glyph: "󰻠"
        label: "CPU"
        value: metricsWindow.m ? metricsWindow.m.cpu.text + " · " + metricsWindow.m.cpu.tempText : "—"
        valueColor: metricsWindow.m ? metricsWindow.textTone(metricsWindow.m.cpu.temp, 90) : g.fg
        lineColor: metricsWindow.m ? metricsWindow.tone(metricsWindow.m.cpu.usage, 90) : g.accent
        points: metricsWindow.m && metricsWindow.m.history ? metricsWindow.m.history.cpu : []
      }
      MetricRow {
        glyph: "󰢮"
        label: "GPU"
        value: metricsWindow.m ? metricsWindow.m.gpu.text + " · " + metricsWindow.m.gpu.tempText : "—"
        valueColor: metricsWindow.m ? metricsWindow.textTone(metricsWindow.m.gpu.temp, 90) : g.fg
        lineColor: metricsWindow.m ? metricsWindow.tone(metricsWindow.m.gpu.usage, 90) : g.accent
        points: metricsWindow.m && metricsWindow.m.history ? metricsWindow.m.history.gpu : []
      }
      MetricRow {
        glyph: "󰛳"
        label: "Network"
        value: metricsWindow.m ? metricsWindow.m.net.downText + "  " + metricsWindow.m.net.upText : "—"
        maxVal: 500
        points: metricsWindow.m && metricsWindow.m.history ? metricsWindow.m.history.net : []
      }
    }
  }

  // Grab handle against the left edge while collapsed.
  Rectangle {
    anchors.right: hudFrame.right
    anchors.verticalCenter: hudFrame.verticalCenter
    width: 6
    height: 80
    radius: 3
    color: g.accent
    opacity: metricsWindow.isRevealed ? 0 : 0.85
    z: 90

    Behavior on opacity {
      NumberAnimation { duration: g.duration(200) }
    }
  }
}
