import QtQuick 2.15
import "AnimationController.js" as Anim

Item {
    id: fighter
    width: 220
    height: 240

    property color neonColor: "#00E5FF"
    property color coreColor:"#081218"
    property int facing: 1 
    property bool hasHeadband: false
    property string labelText: "P1: USER"
    property var pose: Anim.POSES.IDLE

    readonly property real torsoLen: 56
    readonly property real headRadius: 15
    readonly property real upperArmLen: 34
    readonly property real lowerArmLen: 32
    readonly property real thighLen: 42
    readonly property real shinLen: 42

    property point handPos: Qt.point(0,0)
    property point footpos: Qt.point(0,0)

    onPoseChanged: canvas.requestPaint()
    onFacingChanged: canvas.requiredPaint()

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 8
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

            var hipX = width * 0.5
            var baseHipY = height - 86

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

            var headX = shoulderX + Math.sin(torsoA) * (headRadius + 6)
            var headY = shoulderY - Math.cos(torsoA) * (headRadius + 6)

            var lElbowOff = dir(p.lShoulder, upperArmLen)
            var lHandOff = dir(p.lShoulder + p.lElbow, lowerArmLen)
            var rElbowOff = dir(p.rShoulder, upperArmLen)
            var rHandOff = dir(p.rShoulder + p.rElbow, lowerArmLen)

            function drawLimb(x1, y1, x2, y2, x3, y3, w) {
                ctx.lineCap = "round"
                ctx.lineJoin = "round"

                ctx.strokeStyle = fighter.neonColor
                ctx.globalAlpha = 0.28
                ctx.lineWidth = w + 10
                ctx.beginPath()
                ctx.moveTo(x1, y1); ctx.lineTo(x2, y2); ctx.lineTo(x3, y3)
                ctx.stroke()

                ctx.globalAlpha = 1.0
                ctx.lineWidth = w + 3
                ctx.stroke()

                ctx.strokeStyle = fighter.coreColor
                ctx.lineWidth = w - 2
                ctx.stroke()
            }

            drawLimb(0, hipY, lKneeOff.x, hipY + lKneeOff.y, lKneeOff.x + lFootOff.x, hipY + lKneeOff.y + lFootOff.y, 8)
            drawLimb(shoulderX, shoulderY, shoulderX + lElbowOff.x, shoulderY + lElbowOff.y, shoulderX + lElbowOff.x + lHandOff.x, shoulderY + lElbowOff.y + lHandOff.y, 7)

            ctx.lineCap = "round"
            ctx.strokeStyle = fighter.neonColor
            ctx.globalAlpha = 0.28
            ctx.lineWidth = 22
            ctx.beginPath(); ctx.moveTo(0, hipY); ctx.lineTo(shoulderX, shoulderY); ctx.stroke()
            ctx.globalAlpha = 1.0
            ctx.lineWidth = 14
            ctx.stroke()
            ctx.strokeStyle = fighter.coreColor
            ctx.lineWidth = 9
            ctx.stroke()

            ctx.beginPath()
            ctx.arc(headX, headY, headRadius, 0, Math.PI * 2)
            ctx.fillStyle = fighter.coreColor
            ctx.fill()
            ctx.lineWidth = 3
            ctx.strokeStyle = fighter.neonColor
            ctx.stroke()

            if (fighter.hasHeadband) {
                ctx.beginPath()
                ctx.moveTo(headX - headRadius , headY - 4)
                ctx.lineTo(headX + headRadius , headY - 4 )
                ctx.lineWidth = 4
                ctx.strokeStyle = fighter,neonColor
                ctx.stroke()

                ctx.beginPath()
                ctx.moveTo(headX - headRadius , headY - 4 )
                ctx.quadraticCurveTo(headX - 34 , headY - 12 ,   headX - 48 , headY - 2 )
                ctx.lineWidth = 3
                ctx.stroke()
            }

            drawLimb(0, hipY, rKneeOff.x, hipY + rKneeOff.y, rKneeOff.x + rFootOff.x, hipY + rKneeOff.y + rFootOff.y, 8)
            drawLimb(shoulderX, shoulderY, shoulderX + rElbowOff.x, shoulderY + rElbowOff.y, shoulderX + rElbowOff.x + rHandOff.x, shoulderY + rElbowOff.y + rHandOff.y, 7)

            ctx.restore()
        }
    }
}