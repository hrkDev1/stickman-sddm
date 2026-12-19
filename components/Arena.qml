import QtQuick 2.15
import "../characters"
import "../characters/AnimationController.js" as Anim

Item {
    id: arena

    property real breathePhase: 0 
    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            arena.breathePhase += 0.055
            var t = (Math.sin(arena.breathePhase) + 1) * 0.5
            p1.pose = Anim.blendPoses(Anim.POSES.IDLE, Anim.POSES.IDLE_BREATHE, t)
            cpu.pose = Anim.blendPoses(Anim.POSES.IDLE, Anim.POSES.IDLE_BREATHE, 1 - t)
        }
    }

    Canvas {
        id: floorGrid
        property color coreColor: "#061116"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 54
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()

            var grad = ctx.createLinearGradient(0,0,width,0)
            grad.addColorStop(0.0 ,"#00151A" )
            grad.addColorStop(0.25 , "#00E5FF")
            grad.addColorStop(0.5, "#3E4C59")
            grad.addColorStop(0.75, "#FF1744")
            grad.addColorStop(1.0, "#1A0408")

            ctx.strokeStyle = grad
            ctx.lineWidth = 2
            ctx.beginPath()
            ctx.moveTo(0 , 1)
            ctx.lineTo(width , 1)
            ctx.stroke()

            ctx.strokeStyle = "#16202A"
            ctx.lineWidth = 1
            var cols = 16 
            for (var i = 0 ; i<=cols;i++){
                var topX = (width/cols)* i
                var botX = width *0.5 + (topX - width * 0.5) * 1.45
                ctx.beginPath()
                ctx.moveTo(topX , 1)
                ctx.lineTo(botX , height)
                ctx.stroke()
            }
            onWidthChanged: requestPaint()
        }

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
    
}    