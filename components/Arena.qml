import QtQuick 2.15
import "../other"
import "../other/AnimationController.js" as Anim
import "../other/AIController.js" as AI

Item {
    id: arena

    property real breathePhase: 0
    property bool moveLeft: false
    property bool moveRight: false
    property real p1X: 0 
    property real p1Speed: 420
    property real walkPhase: 0 
    property bool initialized: false
    property bool crouch: false
    property real p1Y: 0
    property real p1VelY: 0
    property real gravity: 1850
    property real jumpVel: 680
    property real dashTimer: 0
    property int dashDir: 1 
    property real dashSpeed: 1050
    property bool p1Blocking:false
    property string p1AttackType: ""
    property real p1AttackTimer: 0
    property bool p1HitApplied: false
    property real hitstopTimer: 0
    property real cpuKnockbackVel: 0 
    property real p1Health: 100
    property real cpuHealth: 100
    property string aiState: "idle"
    property real aiDecisionTimer: 0
    property string aiDifficulty: "normal"
    property string cpuAttackType: ""
    property real cpuAttackTimer: 0
    property bool cpuHitApplied: false
    property real p1KnockbackVel: 0
    property real cpuX: 0
    property bool cpuInitialized: false
    property real dashCoolldown: 0
    property real cpuHurtTimer: 0
    property string derectedSession: ""
    property var selectedFighter: Registry.FALLBACK
    property bool fighterManuallySelected: false
    

    signal healthChanged(real p1Hp , real cpuHp)

    function setBlock(active) {
        if (p1AttackTimer <=0) {
            p1Blocking = active 
        }
    }

    function triggerAttack(type) {
        if (p1AttackTimer > 0 || p1Blocking || dashTimer > 0 || crouch) return
        p1AttackType = type
        p1AttackTimer = (type == "punch") ? 0.28 : 0.38
        p1HitApplied = false 
    }


    function setCrouch(active) {crouch = active }

    function triggerJump() {
        if (p1Y <= 0.1 && !crouch) {
            p1VelY = jumpVel
        }
    }

    function triggerDash() {
        if (dashCooldown <= 0 && dashTimer <=0){
            dashDir = (moveRight ? 1 : (moveLeft ? -1 : p1.facing))
            dashTimer = 0.16
            dashCooldown = 0.65
        }
    }

    function resetRound() {
        p1Health = 100
        cpuHealth = 100
        p1X = width * 0.34 - p1.width * 0.5
        cpuX = width * 0.66 - cpu.width * 0.5
        p1Y = 0 ; p1VelY = 0 
        p1AttackTimer = 0 ; cpuAttackTimer = 0 
        p1KnockbackVel = 0 ; cpuKnockbackVel = 0 
        aiState = "idle"
        healthChanged(p1Health , cpuHealth)
    }

    function setSession(sessionName) {
        detecctedSession = sessionName
        if (!fighterManuallySelected) {
            applyFighter(Registry.resolveBySessionNaame(sessionName))
        }
    }

    function selectFighter(fighterObj) {
        fighterManuallySelected = true
        applyFighter(fighterObj || Registry.FALLBACK)
    }

    function applyFighter(f) {
        selectedFighter = f 
        cpu.neonColor = f.visual.accent
        cpu.coreColor = f.visual.core
        cpu.labelText = f.identity.name + " // " + f.identity.title
        combat.highlightSessionSelection()
    }

    onWidthChanged: {
        if (!initialized && width > 0) {
            p1X = width * 0.34 - p1.width * 0.5
            initialized = true
        }
        if(!cpuInitialized && width > 0 ) {
            cpuX = width * 0.66 - cpu.width * 0.5
            cpuInitialized = true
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
            if(arena.dashCooldown > 0) arena.dashCooldown = Math.max(0, arena.dashCooldown - dt )
            var dir = (arena.moveRight ? 1 : 0) - (arena.moveLeft ? 1 : 0)
            var cpuAttackPose = null
            var isDashing = arena.dashTimer > 0
            var isMoving = dir !== 0 && !isDashing && !arena.crouch
            var distToP1 = Math.abs((arena.cpuX + cpu.width * 0.5) - (arena.p1X + p1.width * 0.5))
            cpuAttackPose = null

            if (arena.cpuHurtTimer <= 0 && arena.cpuHealth > 0 && arena.p1Health > 0 ) {
                arena.aiDecisionTimer -=dt
                if (arena.aiDecisionTimer <=0){
                    var d = AI.decide({
                        difficulty: arena.aiDifficulty , 
                        distToP1: distToP1,
                        p1AttackTimer: arena.p1AttackTimer,
                        cpuAttackTimer: arena.cpuAttackTimer
                    })
                    arena.aiState = d.state
                    arena.aiDecisionTimer = d.nextTimer
                    if (d.attackType !== ""){
                        arena.cpuAttackType = d.attackType
                        arena.cpuAttackTimer = d.attackDuration
                        arena.cpuHitApplied = false
                    }
                }
            }

            if (arena.cpuAttackTimer <= 0 ) {
                arena.cpuX += AI.getMoveDelta(arena.aiState , cpu.facing , arena.aiDifficulty , dt)
                var maxCpuBound = Math.max(0 , arena.width - cpu.width)
                arena.cpuX = Math.max(0 , Math.min(maxCpuBound , arena.cpuX))
            }
            
            if (arena.hitstopTimer > 0) {
                arena.hitstopTimer = Math.max(0 , arena.hitstopTimer - dt)
                return
            }

            if (arena.cpuHurtTimer > 0 ) arena.cpuHurtTimer = Math.max(0 , cpuHurtTimer - dt)
            if (Math.abs(arena.cpuKnockbackVel) > 1) {
                arena.cpuX += arena.cpuKnockbackVel * dt
                arena.cpuKnockbackVel *= 0.82
                var maxCpuX = Math.max(0 , arena.width - cpu.width)
                arena.cpuX = Math.max(0 , Math.min(maxCpuX , arena.cpuX))
            }

            var p1AttackPose = null

            if(arena.p1AttackTimer > 0 ) {
                arena.p1AttackTimer = Math.max(0, arena.p1AttackTimer - dt)
                var isPunch = arena.p1AttackType === "punch"
                var total = isPunch ? 0.28 : 0.38
                var elapsed = total - arena.p1AttackTimer
                if (elapsed < 0.07) {
                    p1AttackPose = isPunch ? Anim.POSES.PUNCH_WINDUP : Anim.POSES.KICK_ACTIVE

                    if (!arena.p1HitApplied) {
                        var dist = Math.abs((arena.p1X + p1.width * 0.5 ) - (cpu.x + cpu.width * 0.5))
                        var reach = isPunch ? 115 : 138
                        var facingCpu = (p1.facing === 1 && cpu.x >= arena.p1X) || (p1.facing === -1 && cpu.x <= arena.p1X)
                        if (dist <= reach && facingCpu) {
                            arena.p1HitApplied = true
                            var dmg = isPunch ? 8 : 13
                            arena.cpuHealth = Math.max(0, arena.cpuHealth - dmg)
                            arena.cpuKnockbackVel = p1.facing * (isPunch ? 260 : 420)
                            arena.cpuHurtTimer = 0.22
                            arena.hitstopTimer = isPunch ? 0.035 : 0.055
                            arena.healthChanged(arena.p1Health, arena.cpuHealth)
                        }
                    }
                } else {
                    p1AttackPose = Anim.POSES.IDLE
                }

                if (arena.p1AttackTimer <= 0){
                    arena.p1AttackType = ""
                }
            }

            if (isDashing) {
                arena.dashTimer = Math.max(0, arena.dashTimer - dt )
                arena.p1X += arena.dashDir * arena.dashSpeed * dt 
            } else if (isMoving) {
                arena.p1X += dir * arena.p1Speed * dt 
                arena.walkPhase += 0.18
            }

            var maxX = Math.max(0,arena.width - p1.width)
            arena.p1X = Math.max(0, Math.min(maxX , arena.p1X))

            if (arena.p1Y > 0 || arena.p1VelY > 0) {
                arena.p1Y += arena.p1VelY * dt
                arena.p1VelY -= arena.gravity * dt
                if (arena.p1Y <= 0) {
                    arena.p1Y = 0
                    arena.p1VelY = 0
                }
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
            var isAirborne = arena.p1Y > 1
            var p1Base = isAirborne
                ? Anim.POSES.JUMP
                : (arena.crouch
                    ? Anim.POSES.CROUCH
                    : (isMoving
                        ? Anim.blendPoses(Anim.POSES.WALK_A, Anim.POSES.WALK_B, (Math.sin(arena.walkPhase) + 1) * 0.5)
                        : Anim.blendPoses(Anim.POSES.IDLE, Anim.POSES.IDLE_BREATHE, t)))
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
        anchors.bottomMargin : arena.p1Y 
        neonColor: "#00E5FF"
        coreColor: "#061116"
        facing: 1
        hasHeadband: true
        labelText: "P1: USER"
    }

    Stickman {
        id: cpu
        x: arena.cpuX
        anchors.bottom: floorGrid.top
        neonColor: "#FF1744"
        coreColor: "#140609"
        facing: -1
        hasHeadband: false
        labelText: "CPU: AI (NORMAL)"
    }
}

