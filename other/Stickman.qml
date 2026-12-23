import QtQuick 2.15
import "AnimationController.js" as Anim

Item {
    id: fighter
    width: 270
    height: 300

    property color neonColor: "#00E5FF"
    property color coreColor: "#081218"
    property int facing: 1
    property bool hasHeadband: false
    property string labelText: "P1: USER"
    property var pose: Anim.POSES.IDLE
    property real swayPhase: 0
    property real hitFlash: 0

    readonly property real torsoLen: 70
    readonly property real headRadius: 19
    readonly property real upperArmLen: 42
    readonly property real lowerArmLen: 40
    readonly property real thighLen: 52
    readonly property real shinLen: 52

    property point handPos: Qt.point(0, 0)
    property point footpos: Qt.point(0, 0)

    onPoseChanged: canvas.requestPaint()
    onFacingChanged: canvas.requestPaint()
    onHitFlashChanged: canvas.requestPaint()
    onNeonColorChanged: canvas.requestPaint()

    function triggerHitFlash() {
        flashAnim.restart()
    }

    NumberAnimation {
        id: flashAnim
        target: fighter
        property: "hitFlash"
        from: 1.0
        to: 0.0
        duration: 180
        easing.type: Easing.OutQuad
    }

    // Subtle neon ground glow under feet
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -4
        width: 110
        height: 12
        radius: 6
        color: fighter.neonColor
        opacity: 0.22
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 6
        width: tagText.implicitWidth + 16
        height: 20
        radius: 4
        color: "#CC070B10"
        border.width: 1
        border.color: fighter.neonColor

        Text {
            id: tagText
            anchors.centerIn: parent
            text: fighter.labelText
            color: fighter.neonColor
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 1
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        renderTarget: Canvas.FramebufferObject

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()

            var deg = Math.PI / 180
            var p = fighter.pose
            var strokeNeon = fighter.hitFlash > 0.25 ? "#FFFFFF" : fighter.neonColor

            var hipX = width * 0.5

            function dir(angleDeg, len) {
                var a = angleDeg * deg
                return { x: Math.sin(a) * len, y: Math.cos(a) * len }
            }

            ctx.save()
            ctx.translate(hipX, 0)
            ctx.scale(fighter.facing, 1)

            var lKneeOff = dir(p.lHip, thighLen)
            var lFootOff = dir(p.lHip + p.lKnee, shinLen)
            var rKneeOff = dir(p.rHip, thighLen)
            var rFootOff = dir(p.rHip + p.rKnee, shinLen)

            var maxLegDrop = Math.max(lKneeOff.y + lFootOff.y, rKneeOff.y + rFootOff.y)
            var hipY = (height - 4) - maxLegDrop

            var torsoA = p.torso * deg
            var shoulderX = Math.sin(torsoA) * torsoLen
            var shoulderY = hipY - Math.cos(torsoA) * torsoLen + p.headOffset

            var headX = shoulderX + Math.sin(torsoA) * (headRadius + 7)
            var headY = shoulderY - Math.cos(torsoA) * (headRadius + 7)

            var lElbowOff = dir(p.lShoulder, upperArmLen)
            var lHandOff = dir(p.lShoulder + p.lElbow, lowerArmLen)
            var rElbowOff = dir(p.rShoulder, upperArmLen)
            var rHandOff = dir(p.rShoulder + p.rElbow, lowerArmLen)

            function drawLimb(x1, y1, x2, y2, x3, y3, w) {
                ctx.lineCap = "round"
                ctx.lineJoin = "round"

                ctx.strokeStyle = strokeNeon
                ctx.globalAlpha = fighter.hitFlash > 0.25 ? 0.5 : 0.28
                ctx.lineWidth = w + 12
                ctx.beginPath()
                ctx.moveTo(x1, y1); ctx.lineTo(x2, y2); ctx.lineTo(x3, y3)
                ctx.stroke()

                ctx.globalAlpha = 1.0
                ctx.lineWidth = w + 3.5
                ctx.stroke()

                ctx.strokeStyle = fighter.coreColor
                ctx.lineWidth = w - 2.5
                ctx.stroke()
            }

            drawLimb(0, hipY, lKneeOff.x, hipY + lKneeOff.y, lKneeOff.x + lFootOff.x, hipY + lKneeOff.y + lFootOff.y, 10)
            drawLimb(shoulderX, shoulderY, shoulderX + lElbowOff.x, shoulderY + lElbowOff.y, shoulderX + lElbowOff.x + lHandOff.x, shoulderY + lElbowOff.y + lHandOff.y, 9)

            ctx.lineCap = "round"
            ctx.strokeStyle = strokeNeon
            ctx.globalAlpha = fighter.hitFlash > 0.25 ? 0.5 : 0.28
            ctx.lineWidth = 26
            ctx.beginPath(); ctx.moveTo(0, hipY); ctx.lineTo(shoulderX, shoulderY); ctx.stroke()
            ctx.globalAlpha = 1.0
            ctx.lineWidth = 17
            ctx.stroke()
            ctx.strokeStyle = fighter.coreColor
            ctx.lineWidth = 11
            ctx.stroke()

            ctx.beginPath()
            ctx.arc(headX, headY, headRadius, 0, Math.PI * 2)
            ctx.fillStyle = fighter.coreColor
            ctx.fill()
            ctx.lineWidth = 3.5
            ctx.strokeStyle = strokeNeon
            ctx.stroke()

            if (fighter.hasHeadband) {
                var wave1 = Math.sin(fighter.swayPhase) * 9
                var wave2 = Math.cos(fighter.swayPhase * 1.3) * 11

                ctx.beginPath()
                ctx.moveTo(headX - headRadius, headY - 5)
                ctx.lineTo(headX + headRadius, headY - 5)
                ctx.lineWidth = 4.5
                ctx.strokeStyle = strokeNeon
                ctx.stroke()

                // Flowing animated headband tails
                ctx.globalAlpha = 0.9
                ctx.beginPath()
                ctx.moveTo(headX - headRadius, headY - 5)
                ctx.quadraticCurveTo(headX - 42, headY - 14 + wave1, headX - 66, headY - 2 + wave2)
                ctx.lineWidth = 3.5
                ctx.stroke()

                ctx.globalAlpha = 0.55
                ctx.beginPath()
                ctx.moveTo(headX - headRadius, headY - 3)
                ctx.quadraticCurveTo(headX - 36, headY - 2 - wave1 * 0.7, headX - 54, headY + 8 - wave2 * 0.6)
                ctx.lineWidth = 2.5
                ctx.stroke()
                ctx.globalAlpha = 1.0
            }

            drawLimb(0, hipY, rKneeOff.x, hipY + rKneeOff.y, rKneeOff.x + rFootOff.x, hipY + rKneeOff.y + rFootOff.y, 10)
            drawLimb(shoulderX, shoulderY, shoulderX + rElbowOff.x, shoulderY + rElbowOff.y, shoulderX + rElbowOff.x + rHandOff.x, shoulderY + rElbowOff.y + rHandOff.y, 9)

            ctx.restore()
        }
    }
}