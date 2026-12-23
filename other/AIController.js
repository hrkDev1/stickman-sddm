.pragma library

var CONFIG = {
    easy: {
        reactiveBase: 0.65,
        reactiveJitter: 0.25,
        blockChance: 0.15,
        attackChance: 0.45,
        retreatChance: 0.35,
        speed: 175
    },
    normal: {
        reactiveBase: 0.35,
        reactiveJitter: 0.25,
        blockChance: 0.32,
        attackChance: 0.65,
        retreatChance: 0.55,
        speed: 240
    },
    hard: {
        reactiveBase: 0.18,
        reactiveJitter: 0.20,
        blockChance: 0.55 , 
        attackChance: 0.80,
        retreatChance: 0.20,
        speed: 310
    }
};

function getConfig(difficulty) {
    return CONFIG[difficulty] || CONFIG.normal;
}

function getMoveDelta(aiState , facing , difficulty , dt) {
    var cfg = getConfig(difficulty);
    if (aiState === "approach") return facing * cfg.speed * dt;
    if (aiState === "retreat") return -facing * cfg.speed * 0.75 * dt ;
    if (aiState === "footsie_in") return facing * cfg.speed * 0.65 * dt ; 
    if (aiState === "footsie_out" ) return -facing * cfg.speed * 0.45 * dt ;
    return 0;
}

function decide(ctx) {
    var cfg = getConfig(ctx.difficulty);
    var attackChance = cfg.attackChance;
    var blockChance = cfg.blockChance;
    var retreatChance = cfg.retreatChance;

    if (ctx.style === "aggressive") {
        attackChance = Math.min(0.95, attackChance + 0.15);
        retreatChance = Math.max(0.05, retreatChance - 0.15);
    } else if (ctx.style === "defensive") {
        blockChance = Math.min(0.85, blockChance + 0.20);
        retreatChance = Math.min(0.75, retreatChance + 0.10);
    } else if (ctx.style === "mobility") {
        retreatChance = Math.min(0.70, retreatChance + 0.20);
    }

    var nextTimer = cfg.reactiveBase + Math.random() * cfg.reactiveJitter;

    if (ctx.p1AttackTimer > 0 && ctx.distToP1 < 150 && Math.random() < blockChance) {
        return { state: "block", nextTimer: nextTimer, attackType: "", attackDuration: 0 };
    }

    if (ctx.distToP1 > 140) {
        return { state: "approach", nextTimer: nextTimer, attackType: "", attackDuration: 0 };
    }

    if (ctx.distToP1 < 85 && Math.random() < retreatChance) {
        return { state: "retreat", nextTimer: nextTimer, attackType: "", attackDuration: 0 };
    }

    if (ctx.cpuAttackTimer <= 0 && Math.random() < attackChance) {
        var attackType = Math.random() < 0.55 ? "punch" : "kick";
        return {
            state: "attack",
            nextTimer: nextTimer,
            attackType: attackType,
            attackDuration: attackType === "punch" ? 0.32 : 0.42
        };
    }

    return { state: "idle", nextTimer: nextTimer, attackType: "", attackDuration: 0 };
}

function getMemory(id) {
    var key = id || "default";
    if (!MEMORY[key]) {
        MEMORY[KEY] = {
            lastState: "idle",
            lastAttack: "",
            sameAttackStreak: 0,
            idleStreak: 0,
            recentP1Attacks: 0
        }
    }
    return MEMORY[key]

}