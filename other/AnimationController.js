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
        torso: -8,
        headOffset: 4,
        lShoulder: 55,  lElbow: -120,
        rShoulder: 65,  rElbow: -125,
        lHip: -18,      lKnee: 26,
        rHip: 18,       rKnee: 26
    },
    DODGE: {
        torso: -26,
        headOffset: 2,
        lShoulder: -40, lElbow: -60,
        rShoulder: 20,  rElbow: -75,
        lHip: -24,      lKnee: 28,
        rHip: 20,       rKnee: 12
    },
    VICTORY: {
        torso: 0,
        headOffset: 0,
        lShoulder: -15, lElbow: -90,
        rShoulder: -145, rElbow: -20,
        lHip: -12,      lKnee: 10,
        rHip: 12,       rKnee: 10
    },
    JUMP: {
        torso: 12,
        headOffset: 0,
        lShoulder: -65, lElbow: -85,
        rShoulder: 55,  rElbow: -85,
        lHip: -45,      lKnee: 75,
        rHip: 35,       rKnee: 65
    },
    DASH: {
        torso: 32,
        headOffset: 4,
        lShoulder: -65, lElbow: -20,
        rShoulder: -45, rElbow: -15,
        lHip: -48,      lKnee: 25,
        rHip: 42,       rKnee: 15
    },
    CROUCH: {
        torso: 24,
        headOffset: 6,
        lShoulder: 35,  lElbow: -110,
        rShoulder: 45,  rElbow: -115,
        lHip: -65,      lKnee: 95,
        rHip: 55,       rKnee: 85
    },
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