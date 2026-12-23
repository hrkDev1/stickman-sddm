.pragma library

var CONFIG = {
    easy: {
        reactiveBase: 0.55,
        reactiveJitter: 0.25,
        blockChance: 0.20,
        attackChance: 0.45,
        retreatChance: 0.35,
        whiffPunishSkill: 0.15,
        comboBias: 0.10,
        mistakeRate: 0.28,
        speed: 175
    },
    normal: {
        reactiveBase: 0.30,
        reactiveJitter: 0.20,
        blockChance: 0.38,
        attackChance: 0.65,
        retreatChance: 0.45,
        whiffPunishSkill: 0.45,
        comboBias: 0.35,
        mistakeRate: 0.12,
        speed: 240
    },
    hard: {
        reactiveBase: 0.15,
        reactiveJitter: 0.15,
        blockChance: 0.60,
        attackChance: 0.80,
        retreatChance: 0.25,
        whiffPunishSkill: 0.82,
        comboBias: 0.65,
        mistakeRate: 0.04,
        speed: 310
    }
};

var MEMORY = {};

function clamp(val, min, max) {
    return Math.max(min, Math.min(max, val));
}

function getConfig(difficulty) {
    return CONFIG[difficulty] || CONFIG.normal;
}

function getMoveDelta(aiState, facing, difficulty, dt) {
    var cfg = getConfig(difficulty);
    if (aiState === "approach") return facing * cfg.speed * dt;
    if (aiState === "footsie_in") return facing * cfg.speed * 0.65 * dt;
    if (aiState === "retreat") return -facing * cfg.speed * 0.78 * dt;
    if (aiState === "footsie_out") return -facing * cfg.speed * 0.45 * dt;
    return 0;
}


function getMemory(id) {
    var key = id || "default";
    if (!MEMORY[key]) {
        MEMORY[key] = {
            lastState: "idle",
            lastAttack: "",
            sameAttackStreak: 0,
            idleStreak: 0,
            recentP1Attacks: 0
        };
    }
    return MEMORY[key];
}

function resetMemory(id) {
    if (id) {
        delete MEMORY[id];
    } else {
        MEMORY = {};
    }
}

function updatePlayerHabit(mem, p1AttackTimer) {
    if (p1AttackTimer > 0) {
        mem.recentP1Attacks = Math.min(5, mem.recentP1Attacks + 1);
    } else {
        mem.recentP1Attacks = Math.max(0, mem.recentP1Attacks - 0.5);
    }
}

function commitDecision(mem, state, attackType, attackDuration, nextTimer) {
    mem.lastState = state;

    if (state === "attack") {
        if (mem.lastAttack === attackType) {
            mem.sameAttackStreak += 1;
        } else {
            mem.lastAttack = attackType;
            mem.sameAttackStreak = 1;
        }
        mem.idleStreak = 0;
    } else if (state === "idle") {
        mem.idleStreak += 1;
    } else {
        mem.idleStreak = 0;
    }

    return {
        state: state,
        nextTimer: nextTimer,
        attackType: attackType || "",
        attackDuration: attackDuration || 0
    };
}

function computeWeights(cfg, ctx, mem) {
    var style = ctx.style || "balanced";
    var w = {
        attack: cfg.attackChance,
        block: cfg.blockChance,
        retreat: cfg.retreatChance
    };

    if (style === "aggressive") {
        w.attack += 0.18;
        w.retreat -= 0.18;
    } else if (style === "defensive") {
        w.block += 0.22;
        w.retreat += 0.12;
        w.attack -= 0.08;
    } else if (style === "mobility") {
        w.retreat += 0.18;
        w.attack += 0.05;
    }

    if (typeof ctx.cpuHealth === "number" && typeof ctx.p1Health === "number") {
        var hpDiff = ctx.cpuHealth - ctx.p1Health;
        if (hpDiff < -25) {
            w.attack += 0.12;
        } else if (hpDiff > 25 && style !== "aggressive") {
            w.block += 0.10;
            w.retreat += 0.08;
        }
    }

    if (mem.recentP1Attacks >= 3 && ctx.distToP1 < 130) {
        w.block += 0.15;
    }

    return w;
}

function pickAttackType(dist, style, mem) {
    var kickProb = 0.45;

    if (dist < 72) {
        kickProb = 0.22;
    } else if (dist > 105) {
        kickProb = 0.75;
    }

    if (style === "aggressive") kickProb -= 0.08;
    if (style === "defensive") kickProb += 0.12;

    if (mem.sameAttackStreak >= 2) {
        kickProb = (mem.lastAttack === "kick") ? 0.15 : 0.85;
    }

    var type = Math.random() < clamp(kickProb, 0.1, 0.9) ? "kick" : "punch";
    return {
        type: type,
        duration: type === "punch" ? 0.32 : 0.42
    };
}

function evalMistake(cfg) {
    if (Math.random() < cfg.mistakeRate) {
        return { state: "idle", attackType: "", attackDuration: 0, timer: cfg.reactiveBase * 0.8 };
    }
    return null;
}

function evalDefenseOrPunish(cfg, ctx, weights) {
    if (ctx.p1AttackTimer <= 0) return null;

    if (ctx.distToP1 < 140) {
        if (Math.random() < clamp(weights.block, 0.05, 0.90)) {
            return {
                state: "block",
                attackType: "",
                attackDuration: 0,
                timer: Math.min(ctx.p1AttackTimer + 0.05, 0.40)
            };
        }
    } else if (ctx.distToP1 < 210 && ctx.cpuAttackTimer <= 0) {
        if (Math.random() < cfg.whiffPunishSkill) {
            return { state: "approach", attackType: "", attackDuration: 0, timer: 0.12 };
        }
    }

    return null;
}

function evalLongRange(ctx, nextTimer) {
    if (ctx.distToP1 > 155) {
        return {
            state: "approach",
            attackType: "",
            attackDuration: 0,
            timer: Math.max(0.12, nextTimer * 0.8)
        };
    }
    return null;
}

function evalCloseRange(cfg, ctx, weights, mem, nextTimer) {
    if (ctx.distToP1 >= 82) return null;

    if (ctx.nearWall) {
        if (ctx.cpuAttackTimer <= 0 && Math.random() < clamp(weights.attack, 0.2, 0.95)) {
            var escapeMove = pickAttackType(ctx.distToP1, ctx.style, mem);
            return {
                state: "attack",
                attackType: escapeMove.type,
                attackDuration: escapeMove.duration,
                timer: escapeMove.duration * 0.9
            };
        }
        return { state: "block", attackType: "", attackDuration: 0, timer: 0.22 };
    }

    if (mem.lastState !== "approach" && Math.random() < clamp(weights.retreat, 0.05, 0.80)) {
        return {
            state: "retreat",
            attackType: "",
            attackDuration: 0,
            timer: nextTimer * 0.9
        };
    }

    return null;
}

function evalStrikeWindow(cfg, ctx, weights, mem, nextTimer) {
    if (ctx.cpuAttackTimer > 0) return null;

    var effectiveAttackChance = weights.attack + (mem.idleStreak * 0.15);

    if (ctx.distToP1 <= 135 && Math.random() < clamp(effectiveAttackChance, 0.15, 0.95)) {
        var move = pickAttackType(ctx.distToP1, ctx.style, mem);
        var followUpTimer = Math.random() < cfg.comboBias ? move.duration * 0.85 : nextTimer;
        return {
            state: "attack",
            attackType: move.type,
            attackDuration: move.duration,
            timer: followUpTimer
        };
    }

    if (ctx.distToP1 > 110 && ctx.distToP1 <= 155 && Math.random() < 0.45) {
        return { state: "approach", attackType: "", attackDuration: 0, timer: 0.18 };
    }

    return null;
}

function evalCooldownRetreat(ctx) {
    if (ctx.cpuAttackTimer > 0 && ctx.distToP1 < 95 && !ctx.nearWall && Math.random() < 0.50) {
        return { state: "retreat", attackType: "", attackDuration: 0, timer: 0.18 };
    }
    return null;
}

function decide(ctx) {
    var cfg = getConfig(ctx.difficulty);
    var mem = getMemory(ctx.cpuId);
    var nextTimer = cfg.reactiveBase + Math.random() * cfg.reactiveJitter;

    updatePlayerHabit(mem, ctx.p1AttackTimer);
    var weights = computeWeights(cfg, ctx, mem);

    var choice =
        evalMistake(cfg) ||
        evalDefenseOrPunish(cfg, ctx, weights) ||
        evalLongRange(ctx, nextTimer) ||
        evalCloseRange(cfg, ctx, weights, mem, nextTimer) ||
        evalStrikeWindow(cfg, ctx, weights, mem, nextTimer) ||
        evalCooldownRetreat(ctx) ||
        { state: "idle", attackType: "", attackDuration: 0, timer: Math.max(0.10, nextTimer * 0.75) };

    return commitDecision(mem, choice.state, choice.attackType, choice.attackDuration, choice.timer);
}
