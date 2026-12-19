import QtQuick

// One usage ring in the glass style shared with the AI quota cards: the
// share used inside, the name and amount beneath.
Item {
  id: ring

  property real percent: 0
  property string title: "Memory"
  property string detail: ""
  property color ringColor: g.accent

  Glass { id: g }

  implicitWidth: 150
  implicitHeight: 88 + 6 + label.implicitHeight + amount.implicitHeight

  Canvas {
    id: canvas
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
    width: 88
    height: 88
    antialiasing: true

    onPaint: {
      var ctx = getContext("2d")
      ctx.reset()
      var c = width / 2, r = 39
      ctx.lineWidth = 7
      ctx.beginPath()
      ctx.arc(c, c, r, 0, 2 * Math.PI)
      ctx.strokeStyle = g.track
      ctx.stroke()
      var share = Math.max(0, Math.min(100, ring.percent)) / 100
      if (share > 0) {
        ctx.beginPath()
        ctx.arc(c, c, r, -Math.PI / 2, -Math.PI / 2 + share * 2 * Math.PI)
        ctx.lineCap = "round"
        ctx.strokeStyle = ring.ringColor
        ctx.stroke()
      }
    }
  }

  onPercentChanged: canvas.requestPaint()
  onRingColorChanged: canvas.requestPaint()
  Component.onCompleted: canvas.requestPaint()

  Txt {
    anchors.centerIn: canvas
    text: Math.round(ring.percent) + "%"
    font.pixelSize: g.title
    font.weight: Font.Bold
  }

  Txt {
    id: label
    anchors.top: canvas.bottom
    anchors.topMargin: 6
    anchors.horizontalCenter: parent.horizontalCenter
    text: ring.title
    font.pixelSize: g.small
    font.weight: Font.DemiBold
  }

  Txt {
    id: amount
    anchors.top: label.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    text: ring.detail
    font.pixelSize: g.caption
    color: g.quiet
  }
}
