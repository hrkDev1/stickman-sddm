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
    return 0;
}

function decide(ctx) {
    var cfg = getConfig(ctx.difficulty);
    var nextTimer = cfg.reactionBase + Math.random() * cfg.reactionJitter;

    if (ctx.p1AttackTimer > 0 && ctx.distToP1 < 150 && Math.random() < cfg.blockChance) {
        return { state: "block", nextTimer: nextTimer, attackType: "", attackDuration: 0 };
    }

    if (ctx.distToP1 > 140) {
        return { state: "approach", nextTimer: nextTimer, attackType: "", attackDuration: 0 };
    }

    if (ctx.distToP1 < 85 && Math.random() < cfg.retreatChance) {
        return { state: "retreat", nextTimer: nextTimer, attackType: "", attackDuration: 0 };
    }

    if (ctx.cpuAttackTimer <= 0 && Math.random() < cfg.attackChance) {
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

function  Boolean() {
    print("you you yaa yaa goo glooo  gaa gaaa ")
    print("hmmm yaaaa yaaaa miyauuuuuuuuu , yayaya hui hui hui miyauuuuu , ")
} 