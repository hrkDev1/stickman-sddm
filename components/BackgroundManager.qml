import QtQuick 2.15

Item {
    id: bgManager

    // 0: Eclipse Ring (mockup), 1: Cyber Grid Horizon, 2: Twin Diagonal Neon Streaks
    property int variant: Math.floor(Math.random() * 3)

    function randomize() {
        variant = Math.floor(Math.random() * 3)
        bgCanvas.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    // Variant 0: Subtle center eclipse ring
    Rectangle {
        visible: bgManager.variant === 0
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -40
        width: Math.min(parent.width, parent.height) * 0.64
        height: width
        radius: width * 0.5
        color: "transparent"
        border.width: 2
        border.color: "#253442"
        opacity: 0.65

        Rectangle {
            anchors.fill: parent
            anchors.margins: 10
            radius: width * 0.5
            color: "transparent"
            border.width: 1
            border.color: "#00E5FF"
            opacity: 0.14
        }
    }

    // Variants 1 & 2: Procedural crisp neon backgrounds
    Canvas {
        id: bgCanvas
        anchors.fill: parent
        visible: bgManager.variant !== 0
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Component.onCompleted: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height

            if (bgManager.variant === 1) {
                // Cyber Horizon Grid
                var midY = h * 0.56
                var glow = ctx.createRadialGradient(w * 0.5, midY, 20, w * 0.5, midY, w * 0.45)
                glow.addColorStop(0.0, "rgba(0, 229, 255, 0.16)")
                glow.addColorStop(0.5, "rgba(255, 23, 68, 0.08)")
                glow.addColorStop(1.0, "rgba(0, 0, 0, 0)")
                ctx.fillStyle = glow
                ctx.fillRect(0, 0, w, h)

                ctx.strokeStyle = "rgba(38, 56, 72, 0.45)"
                ctx.lineWidth = 1
                for (var i = 0; i < 8; i++) {
                    var y = midY + i * i * 7
                    if (y < h) {
                        ctx.beginPath()
                        ctx.moveTo(0, y)
                        ctx.lineTo(w, y)
                        ctx.stroke()
                    }
                }
                for (var j = -8; j <= 8; j++) {
                    ctx.beginPath()
                    ctx.moveTo(w * 0.5 + j * 45, midY)
                    ctx.lineTo(w * 0.5 + j * 185, h)
                    ctx.stroke()
                }
            } else if (bgManager.variant === 2) {
                // Twin Diagonal Neon Streaks
                var leftGrad = ctx.createLinearGradient(0, 0, w * 0.45, h)
                leftGrad.addColorStop(0.0, "rgba(0, 229, 255, 0.16)")
                leftGrad.addColorStop(1.0, "rgba(0, 0, 0, 0)")
                ctx.strokeStyle = leftGrad
                ctx.lineWidth = 3
                for (var k = 0; k < 5; k++) {
                    ctx.beginPath()
                    ctx.moveTo(w * 0.08 + k * 55, 0)
                    ctx.lineTo(w * 0.30 + k * 55, h)
                    ctx.stroke()
                }

                var rightGrad = ctx.createLinearGradient(w, 0, w * 0.55, h)
                rightGrad.addColorStop(0.0, "rgba(255, 23, 68, 0.16)")
                rightGrad.addColorStop(1.0, "rgba(0, 0, 0, 0)")
                ctx.strokeStyle = rightGrad
                for (var m = 0; m < 5; m++) {
                    ctx.beginPath()
                    ctx.moveTo(w * 0.92 - m * 55, 0)
                    ctx.lineTo(w * 0.70 - m * 55, h)
                    ctx.stroke()
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#AA000000" }
            GradientStop { position: 0.3; color: "#00000000" }
            GradientStop { position: 0.7; color: "#00000000" }
            GradientStop { position: 1.0; color: "#CC000000" }
        }
    }
}