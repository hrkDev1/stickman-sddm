import QtQuick 2.15
import "../other"
import "../other/AnimationController.js" as Anim
import "../other/AIController.js" as AI
import "../other/registry.js" as Registry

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
    property real dashCooldown: 0
    property real cpuHurtTimer: 0
    property string detectedSession: ""
    property var selectedFighter: Registry.FALLBACK
    property bool fighterManuallySelected: false

    // Movie/demo mode runs P1 with AI while typing password; P1 never dies
    property bool demoMode: true
    property string p1UserName: "PLAYER 1"
    property string p1AiState: "idle"
    property real p1AiDecisionTimer: 0
    property real p1HurtTimer: 0

    // Round timer & win/loss state
    property real roundTimer: 60
    property real roundStartMs: 0
    property int lastDisplayedSecond: 60
    property int roundNumber: 1
    property int p1Wins: 0
    property int cpuWins: 0
    property string roundState: "fighting" // "fighting" | "round_over"
    property real roundOverTimer: 0
    property string roundBannerText: ""
    property int winsToMatch: 2
    property real sparkX: 0
    property real sparkY: 0
    property real sparkTimer: 0
    property string sparkColor: "#FFFFFF"

    signal healthChanged(real p1Hp , real cpuHp)
    signal roundUpdated(int roundNum, int timerSec, int p1W, int cpuW, string bannerText)
    signal fighterChanged(string fighterName, string fighterTitle, color accentColor)

    function setDemoMode(active) {
        if (demoMode === active) return
        demoMode = active
        if (!active) {
            p1Wins = 0
            cpuWins = 0
            roundNumber = 1
            resetRound()
        } else {
            p1AiState = "idle"
            p1AiDecisionTimer = 0
            roundBannerText = ""
            roundState = "fighting"
            roundTimer = 60
            lastDisplayedSecond = 60
            roundUpdated(roundNumber, 60, p1Wins, cpuWins, "")
        }
    }

    function setUserName(name) {
        var clean = name ? String(name).trim() : ""
        p1UserName = clean.length > 0 ? clean.toUpperCase() : "PLAYER 1"
        p1.labelText = p1UserName
    }

    function setBlock(active) {
        if (demoMode || roundState !== "fighting") return
        if (p1AttackTimer <= 0) {
            p1Blocking = active
        }
    }

    function triggerAttack(type) {
        if (demoMode || roundState !== "fighting") return
        if (p1AttackTimer > 0 || p1Blocking || dashTimer > 0 || crouch) return
        p1AttackType = type
        p1AttackTimer = (type == "punch") ? 0.28 : 0.38
        p1HitApplied = false
        sfx.playSwing()
    }

    function setCrouch(active) {
        if (demoMode) return
        crouch = active
    }

    function triggerJump() {
        if (demoMode || roundState !== "fighting") return
        if (p1Y <= 0.1 && !crouch) {
            p1VelY = jumpVel
        }
    }

    function triggerDash() {
        if (demoMode || roundState !== "fighting") return
        if (dashCooldown <= 0 && dashTimer <= 0) {
            dashDir = (moveRight ? 1 : (moveLeft ? -1 : p1.facing))
            dashTimer = 0.16
            dashCooldown = 0.65
            sfx.playDash()
        }
    }

    function resetRound() {
        p1Health = 100
        cpuHealth = 100
        p1X = width * 0.34 - p1.width * 0.5
        cpuX = width * 0.66 - cpu.width * 0.5
        p1Y = 0; p1VelY = 0
        p1AttackTimer = 0; cpuAttackTimer = 0
        p1AttackType = ""; cpuAttackType = ""
        p1Blocking = false; crouch = false
        p1KnockbackVel = 0; cpuKnockbackVel = 0
        p1HurtTimer = 0; cpuHurtTimer = 0
        dashTimer = 0
        aiState = "idle"
        p1AiState = "idle"
        roundTimer = 60
        roundStartMs = Date.now()
        lastDisplayedSecond = 60
        roundState = "fighting"
        roundOverTimer = 0
        roundBannerText = ""
        bgManager.randomize()
        if (!demoMode) sfx.playRoundBell()
        healthChanged(p1Health, cpuHealth)
        roundUpdated(roundNumber, 60, p1Wins, cpuWins, "")
    }

    function finishRound(winner, reason) {
        if (roundState === "round_over") return
        roundState = "round_over"
        roundOverTimer = 2.2
        sfx.playKO()
        p1Blocking = false
        p1AttackTimer = 0
        cpuAttackTimer = 0

        if (winner === "p1") {
            p1Wins += 1
            roundBannerText = (reason === "ko" ? "K.O.! " : "TIME OVER — ") + p1UserName + " WINS"
        } else if (winner === "cpu") {
            cpuWins += 1
            roundBannerText = (reason === "ko" ? "K.O.! " : "TIME OVER — ") + selectedFighter.identity.name + " WINS"
        } else {
            roundBannerText = "DRAW"
        }
        roundUpdated(roundNumber, Math.max(0, Math.ceil(roundTimer)), p1Wins, cpuWins, roundBannerText)
    }

    function setSession(sessionName) {
        detectedSession = sessionName
        if (!fighterManuallySelected) {
            applyFighter(Registry.resolveBySessionName(sessionName))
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
        floorGrid.requestPaint()
        combat.highlightSessionSelection()
    }

    function spawnSpark(x , y , color) {
        sparkX = x 
        sparkY = y 
        sparkColor = color
        sparkTimer = 0.16
        sparkCanvas.requestPaint()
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

    property alias muted: sfx.muted
    function toggleMute() { sfx.toggleMute() }

    SoundManager {
        id: sfx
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
            if (arena.dashCooldown > 0) arena.dashCooldown = Math.max(0, arena.dashCooldown - dt)

            if (arena.roundState === "round_over") {
                arena.roundOverTimer -= dt
                if (arena.roundOverTimer <= 0) {
                    if (arena.p1Wins >= arena.winsToMatch || arena.cpuWins >= arena.winsToMatch) {
                        arena.p1Wins = 0
                        arena.cpuWins = 0
                        arena.roundNumber = 1
                    } else {
                        arena.roundNumber += 1
                    }
                    if (!demoMode) sfx.playRoundBell()
                    arena.resetRound()
                }
                return
            }

            if (!arena.demoMode) {
                if (arena.roundStartMs <= 0) arena.roundStartMs = Date.now()
                var elapsedSec = (Date.now() - arena.roundStartMs) / 1000.0
                arena.roundTimer = Math.max(0, 60.0 - elapsedSec)
                var sec = Math.ceil(arena.roundTimer)
                if (sec !== arena.lastDisplayedSecond) {
                    arena.lastDisplayedSecond = sec
                    arena.roundUpdated(arena.roundNumber, sec, arena.p1Wins, arena.cpuWins, "")
                }
                if (arena.roundTimer <= 0) {
                    var timeWinner = arena.p1Health > arena.cpuHealth ? "p1"
                                   : (arena.cpuHealth > arena.p1Health ? "cpu" : "draw")
                    arena.finishRound(timeWinner, "time")
                    return
                }
            }
            if (arena.sparkTimer > 0) {
                arena.sparkTimer = Math.max(0, arena.sparkTimer - dt)
                sparkCanvas.requestPaint()
            }

            var dir = arena.demoMode ? 0 : ((arena.moveRight ? 1 : 0) - (arena.moveLeft ? 1 : 0))
            var cpuAttackPose = null
            var p1AiMoving = false
            var isDashing = !arena.demoMode && arena.dashTimer > 0
            var isMoving = dir !== 0 && !isDashing && !arena.crouch
            var distToP1 = Math.abs((arena.cpuX + cpu.width * 0.5) - (arena.p1X + p1.width * 0.5))

            if (arena.demoMode) {
                if (arena.p1HurtTimer > 0) arena.p1HurtTimer = Math.max(0, arena.p1HurtTimer - dt)
                if (arena.p1HurtTimer <= 0) {
                    arena.p1AiDecisionTimer -= dt
                    if (arena.p1AiDecisionTimer <= 0) {
                        var pd = AI.decide({
                            difficulty: "normal",
                            distToP1: distToP1,
                            p1AttackTimer: arena.cpuAttackTimer,
                            cpuAttackTimer: arena.p1AttackTimer
                        })
                        arena.p1AiState = pd.state
                        arena.p1AiDecisionTimer = pd.nextTimer
                        arena.p1Blocking = (pd.state === "block")
                        if (pd.attackType !== "") {
                            arena.p1AttackType = pd.attackType
                            arena.p1AttackTimer = pd.attackDuration
                            arena.p1HitApplied = false
                        }
                    }
                }
                if (arena.p1AttackTimer <= 0) {
                    var p1Delta = AI.getMoveDelta(arena.p1AiState, p1.facing, "normal", dt)
                    if (Math.abs(p1Delta) > 0.01) {
                        arena.p1X += p1Delta
                        arena.walkPhase += 0.18
                        p1AiMoving = true
                    }
                }
            }

            if (arena.cpuHurtTimer <= 0 && arena.cpuHealth > 0 && arena.p1Health > 0) {
                arena.aiDecisionTimer -= dt
                if (arena.aiDecisionTimer <= 0) {
                    var d = AI.decide({
                        difficulty: arena.aiDifficulty,
                        style: arena.selectedFighter.combat.style,
                        distToP1: distToP1,
                        p1AttackTimer: arena.p1AttackTimer,
                        cpuAttackTimer: arena.cpuAttackTimer
                    })
                    arena.aiState = d.state
                    arena.aiDecisionTimer = d.nextTimer
                    if (d.attackType !== "") {
                        arena.cpuAttackType = d.attackType
                        arena.cpuAttackTimer = d.attackDuration
                        arena.cpuHitApplied = false
                    }
                }
            }

            if (arena.cpuAttackTimer <= 0) {
                arena.cpuX += AI.getMoveDelta(arena.aiState, cpu.facing, arena.aiDifficulty, dt)
                            * arena.selectedFighter.combat.speed
                var maxCpuBound = Math.max(0, arena.width - cpu.width)
                arena.cpuX = Math.max(0, Math.min(maxCpuBound, arena.cpuX))
            }

            if (arena.hitstopTimer > 0) {
                arena.hitstopTimer = Math.max(0, arena.hitstopTimer - dt)
                return
            }

            if (arena.cpuHurtTimer > 0) arena.cpuHurtTimer = Math.max(0, arena.cpuHurtTimer - dt)
            if (Math.abs(arena.cpuKnockbackVel) > 1) {
                arena.cpuX += arena.cpuKnockbackVel * dt
                arena.cpuKnockbackVel *= 0.82
                var maxCpuX = Math.max(0, arena.width - cpu.width)
                arena.cpuX = Math.max(0, Math.min(maxCpuX, arena.cpuX))
            }

            if (Math.abs(arena.p1KnockbackVel) > 1) {
                arena.p1X += arena.p1KnockbackVel * dt
                arena.p1KnockbackVel *= 0.82
            }

            if (arena.cpuAttackTimer > 0) {
                arena.cpuAttackTimer = Math.max(0, arena.cpuAttackTimer - dt)
                var cPunch = arena.cpuAttackType === "punch"
                var cTotal = cPunch ? 0.32 : 0.42
                var cElapsed = cTotal - arena.cpuAttackTimer
                if (cElapsed < 0.08) {
                    cpuAttackPose = cPunch ? Anim.POSES.PUNCH_ACTIVE : Anim.POSES.KICK_ACTIVE

                    if (!arena.cpuHitApplied) {
                        var cDist = Math.abs((cpu.x + cpu.width * 0.5) - (arena.p1X + p1.width * 0.5))
                        var cReach = cPunch ? 145 : 170
                        var facingP1 = (cpu.facing === 1 && arena.p1X >= cpu.x - 16) || (cpu.facing === -1 && arena.p1X <= cpu.x + 16)
                        if (cDist <= cReach && facingP1) {
                            arena.cpuHitApplied = true

                            var rawDmg = Math.round((cPunch ? 7 : 11) * arena.selectedFighter.combat.attack)
                            var cpuDmg = arena.p1Blocking ? Math.max(1, Math.round(rawDmg * 0.25)) : rawDmg
                            if (arena.demoMode) {
                                arena.p1Health = Math.max(30, arena.p1Health - cpuDmg)
                                if (arena.p1Health <= 30) arena.p1Health = 100
                            } else {
                                arena.p1Health = Math.max(0, arena.p1Health - cpuDmg)
                            }
                            arena.p1KnockbackVel = cpu.facing * (arena.p1Blocking ? 120 : (cPunch ? 240 : 380))
                            arena.p1HurtTimer = 0.20
                            arena.hitstopTimer = cPunch ? 0.03 : 0.05
                            p1.triggerHitFlash()
                            arena.spawnHitBurst((p1.x + p1.width * 0.5 + cpu.x + cpu.width * 0.5) * 0.5, arena.height - 175, cpu.neonColor)
                            if (arena.p1Blocking) sfx.playBlock()
                            else sfx.playHit(cPunch)
                            arena.showDamage(p1.x + p1.width * 0.5, arena.height - 190, cpuDmg, cpu.neonColor, arena.p1Blocking)
                            arena.spawnSpark((arena.p1X + arena.cpuX + cpu.width) * 0.5, arena.height - floorGrid.height - 90, "#00E5FF")
                            arena.healthChanged(arena.p1Health, arena.cpuHealth)
                            if (!arena.demoMode && arena.p1Health <= 0) {
                                arena.finishRound("cpu", "ko")
                                return
                            }
                        }
                    }
                } else {
                    cpuAttackPose = Anim.POSES.IDLE
                }

                if (arena.cpuAttackTimer <= 0) {
                    arena.cpuAttackType = ""
                }
            }

            var p1AttackPose = null

            if (arena.p1AttackTimer > 0) {
                arena.p1AttackTimer = Math.max(0, arena.p1AttackTimer - dt)
                var isPunch = arena.p1AttackType === "punch"
                var total = isPunch ? 0.28 : 0.38
                var elapsed = total - arena.p1AttackTimer
                if (elapsed < 0.08) {
                    p1AttackPose = isPunch ? Anim.POSES.PUNCH_ACTIVE : Anim.POSES.KICK_ACTIVE

                    if (!arena.p1HitApplied) {
                        var dist = Math.abs((arena.p1X + p1.width * 0.5) - (cpu.x + cpu.width * 0.5))
                        var reach = isPunch ? 145 : 170
                        var facingCpu = (p1.facing === 1 && cpu.x >= arena.p1X - 16) || (p1.facing === -1 && cpu.x <= arena.p1X + 16)
                        if (dist <= reach && facingCpu) {
                            arena.p1HitApplied = true
                            var dmg = Math.round((isPunch ? 8 : 13) / arena.selectedFighter.combat.defence)
                            if (arena.demoMode) {
                                arena.cpuHealth = Math.max(20, arena.cpuHealth - dmg)
                                if (arena.cpuHealth <= 20) arena.cpuHealth = 100
                            } else {
                                arena.cpuHealth = Math.max(0, arena.cpuHealth - dmg)
                            }
                            arena.cpuKnockbackVel = p1.facing * (isPunch ? 260 : 420)
                            arena.cpuHurtTimer = 0.22
                            arena.hitstopTimer = isPunch ? 0.035 : 0.055
                            cpu.triggerHitFlash()
                            arena.spawnHitBurst((p1.x + p1.width * 0.5 + cpu.x + cpu.width * 0.5) * 0.5, arena.height - 175, p1.neonColor)
                            sfx.playHit(isPunch)
                            arena.showDamage(cpu.x + cpu.width * 0.5, arena.height - 190, dmg, p1.neonColor, false)
                            arena.spawnSpark((arena.p1X + arena.cpuX + cpu.width) * 0.5, arena.height - floorGrid.height - 90, arena.selectedFighter.visual.accent)
                            arena.healthChanged(arena.p1Health, arena.cpuHealth)
                            if (!arena.demoMode && arena.cpuHealth <= 0) {
                                arena.finishRound("p1", "ko")
                                return
                            }
                        }
                    }
                } else {
                    p1AttackPose = Anim.POSES.IDLE
                }

                if (arena.p1AttackTimer <= 0) {
                    arena.p1AttackType = ""
                }
            }

            if (isDashing) {
                arena.dashTimer = Math.max(0, arena.dashTimer - dt)
                arena.p1X += arena.dashDir * arena.dashSpeed * dt
            } else if (isMoving) {
                arena.p1X += dir * arena.p1Speed * dt
                arena.walkPhase += 0.18
            }

            // Solid barrier between both fighters on ground level so they never overlap
            if (arena.p1Y < 90) {
                var p1Center = arena.p1X + p1.width * 0.5
                var cpuCenter = arena.cpuX + cpu.width * 0.5
                var minSep = 96
                var sepDist = cpuCenter - p1Center
                if (Math.abs(sepDist) < minSep) {
                    var overlap = (minSep - Math.abs(sepDist)) * 0.5
                    var pushDir = (sepDist >= 0) ? 1 : -1
                    arena.p1X -= pushDir * overlap
                    arena.cpuX += pushDir * overlap
                }
            }

            var maxP1 = Math.max(0, arena.width - p1.width)
            var maxCpu = Math.max(0, arena.width - cpu.width)
            arena.p1X = Math.max(0, Math.min(maxP1, arena.p1X))
            arena.cpuX = Math.max(0, Math.min(maxCpu, arena.cpuX))

            if (arena.p1Y > 0 || arena.p1VelY > 0) {
                arena.p1Y += arena.p1VelY * dt
                arena.p1VelY -= arena.gravity * dt
                if (arena.p1Y <= 0) {
                    arena.p1Y = 0
                    arena.p1VelY = 0
                }
            }

            var dx = arena.cpuX - arena.p1X
            if (!arena.demoMode && isDashing) {
                p1.facing = arena.dashDir
            } else if (!arena.demoMode && dir !== 0) {
                p1.facing = dir
            } else if (Math.abs(dx) > 22) {
                p1.facing = (dx > 0) ? 1 : -1
            }
            if (Math.abs(dx) > 22) {
                cpu.facing = (dx < 0) ? 1 : -1
            }

            arena.breathePhase += 0.055
            var t = (Math.sin(arena.breathePhase) + 1) * 0.5
            var isAirborne = arena.p1Y > 1
            var p1Walk = isMoving || p1AiMoving
            p1.swayPhase += isDashing ? 0.36 : (p1Walk ? 0.22 : 0.08)
            var p1Base = isAirborne
                ? Anim.POSES.JUMP
                : (arena.crouch
                    ? Anim.POSES.CROUCH
                    : (p1Walk
                        ? Anim.blendPoses(Anim.POSES.WALK_A, Anim.POSES.WALK_B, (Math.sin(arena.walkPhase) + 1) * 0.5)
                        : Anim.blendPoses(Anim.POSES.IDLE, Anim.POSES.IDLE_BREATHE, t)))
            var p2Base = Anim.blendPoses(Anim.POSES.IDLE, Anim.POSES.IDLE_BREATHE, 1 - t)

            var p1Target = p1AttackPose || (arena.p1Blocking ? Anim.POSES.BLOCK : arena.targetPoseFor(combat.p1Action))
            var p2Target = cpuAttackPose || (arena.aiState === "block" ? Anim.POSES.BLOCK : arena.targetPoseFor(combat.p2Action))

            p1.pose = p1Target ? Anim.blendPoses(p1.pose, p1Target, 0.32) : Anim.blendPoses(p1.pose, p1Base, p1Walk ? 0.35 : 0.18)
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
            grad.addColorStop(0.52 , arena.selectedFighter.visual.accent)
            grad.addColorStop(1.0 , arena.selectedFighter.visual.accent)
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

    Canvas {
        id: sparkCanvas
        anchors.fill: parent
        z: 10
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0,0,width , height)
            if (arena.sparkTimer <=0 ) return

            var progress = 1.0 - (arena.sparkTimer / 0.16)
            var r1 = 6 + progress * 18
            var r2 = 16 + progress * 34
            ctx.save()
            ctx.translate(arena.sparkX , arena.sparkY)
            ctx.strokeStyle = arena.sparkColor
            ctx.globalAlpha = Math.max(0 , 1.0 - progress)
            ctx.lineWidth = 2.5 

            for (var i = 0; i < 8; i++) {
            var angle = (Math.PI * 2 * i) / 8 + progress * 0.25
            ctx.beginPath()
            ctx.moveTo(Math.cos(angle) * r1, Math.sin(angle) * r1)
            ctx.lineTo(Math.cos(angle) * r2, Math.sin(angle) * r2)
            ctx.stroke()
            }
            ctx.restore()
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

    function spawnHitBurst(cx, cy, color) {
        hitBurst.x = cx - hitBurst.width * 0.5
        hitBurst.y = cy - hitBurst.height * 0.5
        hitBurst.border.color = color
        hitBurstAnim.restart()
    }

    Rectangle {
        id: hitBurst
        width: 90
        height: 90
        radius: 45
        color: "transparent"
        border.width: 4
        border.color: "#00E5FF"
        opacity: 0
        scale: 0.2

        ParallelAnimation {
            id: hitBurstAnim
            NumberAnimation {
                target: hitBurst
                property: "scale"
                from: 0.25
                to: 1.55
                duration: 240
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: hitBurst
                property: "opacity"
                from: 0.95
                to: 0.0
                duration: 240
                easing.type: Easing.OutQuad
            }
        }
    }
    Text {
        id: dmgPopup
        text: ""
        color: "#FFFFFF"
        font.pixelSize: 22
        font.bold: true
        opacity: 0
        z: 10
    
        ParallelAnimation {
            id: dmgAnim
            NumberAnimation {
                target: dmgPopup; property: "y"
                from: dmgPopup.y; to: dmgPopup.y - 46
                duration: 420; easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: dmgPopup; property: "opacity"
                from: 1.0; to: 0.0
                duration: 420; easing.type: Easing.InQuad
            }
        }
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: arena; property: "x"; to: -5; duration: 35 }
        NumberAnimation { target: arena; property: "x"; to: 5; duration: 35 }
        NumberAnimation { target: arena; property: "x"; to: -3; duration: 35 }
        NumberAnimation { target: arena; property: "x"; to: 0; duration: 35 }
    }

    function showDamage(cx, cy, amount, color, blocked) {
        dmgPopup.text = blocked ? ("BLOCK -" + amount) : ("-" + amount)
        dmgPopup.color = blocked ? "#9FB3C8" : color
        dmgPopup.x = cx - dmgPopup.implicitWidth * 0.5
        dmgPopup.y = cy - 60
        dmgAnim.restart()
        if (!blocked) shakeAnim.restart()
    }
}

