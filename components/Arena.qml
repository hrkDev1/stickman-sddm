import QtQuick 2.15
import "../characters"
import "../characters/AnimationController.js" as Anim

Item {
    id: arena

    property real breathePhase: 0
    property bool moveLeft: false
    property bool moveRight: false
    property real p1X: 0 
    property real p1Speed: 420
    property real walkPhase: 0 
    property bool initialized: false

    onWidthChanged: {
        if (!initialized && width > 0) {
            p1X = width * 0.34 - p1.width * 0.5
            initialized = true
        }
    }

    signal loginClashDone()

    function triggerLoginClash() { combat.playLoginClash() }
    function onUserSelected() { combat.highlightUserSelection() }
    function onSessionSelected() { combat.highlightSessionSelection() }
    function setmoveLeft(active) {moveLeft = active}
    function setmoveRight(active) {moveRight = active}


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

    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            var dt = 0.016
            var dir = (arena.moveRight ? 1 : 0) - (arena.moveLeft ? 1 : 0)
            var isMoving = dir !== 0

            if (isMoving) {
                arena.p1X += dir * arena.p1Speed * dt
                var maxX = Math.max(0, arena.width - p1.width)
                arena.p1X = Math.max(0, Math.min(maxX, arena.p1X))
                console.log("dir:", dir, "L:", arena.moveLeft, "R:", arena.moveRight, "x:", arena.p1X)
                arena.walkPhase += 0.18
            }

            if (p1.x < cpu.x) {
                p1.facing = 1
                cpu.facing = -1
            } else {
                p1.facing = -1
                cpu.facing = 1
            }



            arena.breathePhase += 0.055
            var t = (Math.sin(arena.breathePhase) + 1) * 0.5
            var p1Base = isMoving
                ? Anim.blendPoses(Anim.POSES.WALK_A, Anim.POSES.WALK_B, (Math.sin(arena.walkPhase) + 1) * 0.5)
                : Anim.blendPoses(Anim.POSES.IDLE, Anim.POSES.IDLE_BREATHE, t)
            var p2Base = Anim.blendPoses(Anim.POSES.IDLE, Anim.POSES.IDLE_BREATHE, 1 - t)

            var p1Target = arena.targetPoseFor(combat.p1Action)
            var p2Target = arena.targetPoseFor(combat.p2Action)

            p1.pose = p1Target ? Anim.blendPoses(p1.pose, p1Target, 0.32) : Anim.blendPoses(p1.pose, p1Base, isMoving ? 0.35 : 0.18)
            cpu.pose = p2Target ? Anim.blendPoses(cpu.pose, p2Target, 0.32) : Anim.blendPoses(cpu.pose, p2Base, 0.18)
        }
    }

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

    Stickman {
        id: p1
        x: arena.p1X
        anchors.bottom: floorGrid.top
        neonColor: "#00E5FF"
        coreColor: "#061116"
        facing: 1
        hasHeadband: true
        labelText: "P1: USER"
    }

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