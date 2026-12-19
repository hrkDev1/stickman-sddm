.pragma library

var POSES = {
    IDLE: {
        torso: 6,
        headOffset: 0,
        lShoulder: -20, lElbow: -110,
        rShoulder: 35,  rElbow: -115,
        lHip: -16,      lKnee: 12,
        rHip: 16,       rKnee: 14
    },
    IDLE_BREATHE: {
        torso: 8,
        headOffset: 3,
        lShoulder: -15, lElbow: -120,
        rShoulder: 40,  rElbow: -125,
        lHip: -18,      lKnee: 18,
        rHip: 18,       rKnee: 20
    },
    WALK_A: {
        torso: 10,
        headOffset: 1,
        lShoulder: -40, lElbow: -40,
        rShoulder: 45,  rElbow: -50,
        lHip: -30,      lKnee: 20,
        rHip: 28,       rKnee: 15
    },
    WALK_B: {
        torso: 10,
        headOffset: 1,
        lShoulder: 30,  lElbow: -40,
        rShoulder: -35, rElbow: -50,
        lHip: 25,       lKnee: 15,
        rHip: -28,      rKnee: 20
    },
    PUNCH_WINDUP: {
        torso: -8,
        headOffset: 2,
        lShoulder: -60, lElbow: -80,
        rShoulder: -25, rElbow: -95,
        lHip: -22,      lKnee: 15,
        rHip: 24,       rKnee: 20
    },
    PUNCH_ACTIVE: {
        torso: 18,
        headOffset: 1,
        lShoulder: -50, lElbow: -80,
        rShoulder: 92,  rElbow: 0,
        lHip: -28,      lKnee: 18,
        rHip: 26,       rKnee: 12
    },
    KICK_ACTIVE: {
        torso: -18,
        headOffset: 0,
        lShoulder: -45, lElbow: -55,
        rShoulder: 35,  rElbow: -70,
        lHip: -12,      lKnee: 10,
        rHip: 95,       rKnee: 0
    },
    BLOCK: {
        torso: -6,
        headOffset: 4,
        lShoulder: 55,  lElbow: -115,
        rShoulder: 65,  rElbow: -125,
        lHip: -18,      lKnee: 25,
        rHip: 18,       rKnee: 25
    }
};

function lerp(a, b, t) {
    return a + (b - a) * t;
}

function blendPoses(poseA, poseB, t) {
    var result = {};
    var keys = Object.keys(poseA);
    for (var i = 0; i < keys.length; i++) {
        var k = keys[i];
        result[k] = lerp(poseA[k], poseB[k], t);
    }
    return result;
}