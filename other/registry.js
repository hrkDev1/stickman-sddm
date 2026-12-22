.pragma library 

function deepFreeze(obj) {
    Object.freeze(obj);
    Object.keys(obj).forEach(function(key)) {
        var val = obj[key];
        if (val && typeof val == "object" && !Object.isFrozen(val)) {
            deepFreeze(val);
        }
    }
    return obj;
}
var fighters = deepFreeze({
    hyprland: {
        id: "hyprland",
        identity: {
            name: "HYPRLAND",
            title: "NEON ASSASSIN",
            tagline: "Smooth. Minimal. Powerful."
        },
        visual: {
            accent: "#FF1744",
            core: "#140609"
        },
        combat: {
            speed: 1.4,
            attack: 1.2,
            defence: 0.8,
            mobility: 1.5,
            style: "aggressive",
            abilities: ["Neon Dash", "Window Slash", "Dynamic Combo"]
        },
        detection: ["hyprland", "uwsm"]
    },
    niri: {
        id: "niri",
        identity: {
            name: "NIRI",
            title: "INFINITE RUNNER",
            tagline: "Never stop moving."
        },
        visual: {
            accent: "#7C4DFF",
            core: "#0E071A"
        },
        combat: {
            speed: 1.35,
            attack: 1.0,
            defence: 0.9,
            mobility: 1.6,
            style: "mobility",
            abilities: ["Infinite Scroll", "Momentum Strike", "Flow State"]
        },
        detection: ["niri"]
    },
    sway: {
        id: "sway",
        identity: {
            name: "SWAY",
            title: "TACTICAL FIGHTER",
            tagline: "Precision over everything."
        },
        visual: {
            accent: "#00E676",
            core: "#04140B"
        },
        combat: {
            speed: 1.05,
            attack: 1.1,
            defence: 1.3,
            mobility: 0.95,
            style: "defensive",
            abilities: ["Precision Strike", "Counter Attack", "Tactical Block"]
        },
        detection: ["sway"]
    },
    plasma: {
        id: "plasma",
        identity: {
            name: "KDE PLASMA",
            title: "MODULAR GUARDIAN",
            tagline: "Power through customization."
        },
        visual: {
            accent: "#448AFF",
            core: "#060D1A"
        },
        combat: {
            speed: 1.0,
            attack: 1.0,
            defence: 1.25,
            mobility: 1.0,
            style: "balanced",
            abilities: ["Plasma Shield", "Modular Attack", "Adaptive Defence"]
        },
        detection: ["plasma", "kde"]
    },
    gnome: {
        id: "gnome",
        identity: {
            name: "GNOME",
            title: "MINIMAL MONK",
            tagline: "Focus on what matters."
        },
        visual: {
            accent: "#FF6D00",
            core: "#1A0C02"
        },
        combat: {
            speed: 0.95,
            attack: 1.05,
            defence: 1.15,
            mobility: 0.95,
            style: "controlled",
            abilities: ["Focus Mode", "Calm Counter", "Precision Strike"]
        },
        detection: ["gnome"]
    },
    i3: {
        id: "i3",
        identity: {
            name: "I3",
            title: "KEYBOARD WARRIOR",
            tagline: "Keyboard is the weapon."
        },
        visual: {
            accent: "#76FF03",
            core: "#0B1603"
        },
        combat: {
            speed: 1.3,
            attack: 1.25,
            defence: 0.85,
            mobility: 1.15,
            style: "aggressive",
            abilities: ["Key Combo", "Rapid Switch", "Grid Attack"]
        },
        detection: ["i3"]
    },
    xfce: {
        id: "xfce",
        identity: {
            name: "XFCE",
            title: "THE VETERAN",
            tagline: "Lightweight. Reliable. Ready."
        },
        visual: {
            accent: "#FFC400",
            core: "#1A1402"
        },
        combat: {
            speed: 0.9,
            attack: 1.15,
            defence: 1.35,
            mobility: 0.85,
            style: "defensive",
            abilities: ["Endurance", "Heavy Counter", "Stability Shield"]
        },
        detection: ["xfce"]
    },
    river: {
        id: "river",
        identity: {
            name: "RIVER",
            title: "FLOW CONTROLLER",
            tagline: "Control the flow."
        },
        visual: {
            accent: "#1DE9B6",
            core: "#041612"
        },
        combat: {
            speed: 1.25,
            attack: 1.0,
            defence: 1.0,
            mobility: 1.4,
            style: "mobility",
            abilities: ["Flow Dash", "Dynamic Reposition", "Wave Strike"]
        },
        detection: ["river"]
    }
});

var FALLBACK = deepFreeze({
    id: "unknown",
    identity: {
        name: "SESSION",
        title: "UNKNOWN CHALLENGER",
        tagline: "Adaptive. Unpredictable."
    },
    visual: {
        accent: "#FF1744",
        core: "#140609"
    },
    combat: {
        speed: 1.0,
        attack: 1.0,
        defence: 1.0,
        mobility: 1.0,
        style: "balanced",
        abilities: ["Strike", "Block", "Dash"]
    },
    detection: []
});

var all_fighters = Object.freeze(
    Object.keys(fighters).map(function(key){return fighters[key]; }));
);

function resolveBySessionName(sessionName) {
    if (!sessionName) return FALLBACK;
    var raw = String(sessionName);
    var lower = raw.toLowerCase();

    for (var i = 0; i < ALL_FIGHTERS.length; i++) {
        var f = ALL_FIGHTERS[i];
        for (var j = 0; j < f.detection.length; j++) {
            if (lower.indexOf(f.detection[j]) !== -1) {
                return f;
            }
        }
    }
    return deepFreeze({
        id: "unknown",
        identity: {
            name: raw.toUpperCase(),
            title: FALLBACK.identity.title,
            tagline: FALLBACK.identity.tagline
        },
        visual: FALLBACK.visual,
        combat: FALLBACK.combat,
        detection: FALLBACK.detection
        });
    }  
} 

function getAllFighters(){
    return all_fighters;
}