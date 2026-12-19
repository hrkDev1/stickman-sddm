import QtQuick 2.15
import "../characters"
import "../characters/AnimationController.js" as Anim

Item {
    id: arena

    property real breathePhase: 0

    signal loginClashDone()

    function triggerLoginClash() { combat.playLoginClash() }
    function onUserSelected() { combat.highlightUserSelection() }
    function onSessionSelected() { combat.highlightSessionSelection() }

    function targetPoseFor(action) {
        if (action === 1) return Anim.POSES.PUNCH_ACTIVE
        if (action === 2) return Anim.POSES.KICK_ACTIVE
        if (action === 3) return Anim.POSES.BLOCK
        if (action === 4) return Anim.POSES.DODGE
        return null
    }

    BackgroundManager {
        id: bgManager
        anchors.fill: parent
    }

    CombatController {
        id: combat
        onClashFinished: arena.loginClashDone()
    }

    // 60 FPS idle breathing + sparring pose blending
    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            arena.breathePhase += 0.055
            var t = (Math.sin(arena.breathePhase) + 1) * 0.5
            var p1Base = Anim.blendPoses(Anim.POSES.IDLE, Anim.POSES.IDLE_BREATHE, t)
            var p2Base = Anim.blendPoses(Anim.POSES.IDLE, Anim.POSES.IDLE_BREATHE, 1 - t)

            var p1Target = arena.targetPoseFor(combat.p1Action)
            var p2Target = arena.targetPoseFor(combat.p2Action)

            p1.pose = p1Target ? Anim.blendPoses(p1.pose, p1Target, 0.32) : Anim.blendPoses(p1.pose, p1Base, 0.18)
            cpu.pose = p2Target ? Anim.blendPoses(cpu.pose, p2Target, 0.32) : Anim.blendPoses(cpu.pose, p2Base, 0.18)
        }
    }

    // Perspective neon grid floor
    Canvas {
        id: floorGrid
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 54
        onWidthChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()

            var grad = ctx.createLinearGradient(0, 0, width, 0)
            grad.addColorStop(0.0, "#00151A")
            grad.addColorStop(0.25, "#00E5FF")
            grad.addColorStop(0.5, "#3E4C59")
            grad.addColorStop(0.75, "#FF1744")
            grad.addColorStop(1.0, "#1A0408")

            ctx.strokeStyle = grad
            ctx.lineWidth = 2
            ctx.beginPath()
            ctx.moveTo(0, 1)
            ctx.lineTo(width, 1)
            ctx.stroke()

            ctx.strokeStyle = "#16202A"
            ctx.lineWidth = 1
            var cols = 16
            for (var i = 0; i <= cols; i++) {
                var topX = (width / cols) * i
                var botX = width * 0.5 + (topX - width * 0.5) * 1.45
                ctx.beginPath()
                ctx.moveTo(topX, 1)
                ctx.lineTo(botX, height)
                ctx.stroke()
            }
            ctx.beginPath()
            ctx.moveTo(0, height * 0.48)
            ctx.lineTo(width, height * 0.48)
            ctx.stroke()
        }
    }

    // Player 1 (Blue)
    Stickman {
        id: p1
        x: arena.width * 0.34 - width * 0.5
        anchors.bottom: floorGrid.top
        neonColor: "#00E5FF"
        coreColor: "#061116"
        facing: 1
        hasHeadband: true
        labelText: "P1: USER"
    }

    // CPU (Red)
    Stickman {
        id: cpu
        x: arena.width * 0.66 - width * 0.5
        anchors.bottom: floorGrid.top
        neonColor: "#FF1744"
        coreColor: "#140609"
        facing: -1
        hasHeadband: false
        labelText: "CPU: AI (NORMAL)"
    }
}