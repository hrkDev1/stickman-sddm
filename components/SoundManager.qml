import QtQuick 2.15
import QtMultimedia 5.15

Item {
    id: sound

    property bool muted: false
    property real bgmVolume: 0.48
    property real sfxVolume: 0.80

    // Looping battle background music
    Audio {
        id: bgm
        source: "../assets/audio/bgm.mp3"
        loops: Audio.Infinite
        autoPlay: true
        volume: sound.muted ? 0.0 : sound.bgmVolume
    }

    // Punch hit fallback (WAV via SoundEffect for instant zero-latency hits)
    SoundEffect {
        id: hitPunch
        source: "../assets/audio/hit_punch.wav"
        volume: sound.muted ? 0.0 : sound.sfxVolume
    }

    // Random hit variation player (OGG 1..18 from hits.zip)
    Audio {
        id: hitRandom
        volume: sound.muted ? 0.0 : sound.sfxVolume
    }

    // Kick / heavy impact (MP3 via Audio)
    Audio {
        id: hitKick
        source: "../assets/audio/hit_kick.mp3"
        volume: sound.muted ? 0.0 : sound.sfxVolume
    }

    // Attack swing whoosh (MP3 via Audio)
    Audio {
        id: whooshPunch
        source: "../assets/audio/whoosh_punch.mp3"
        volume: sound.muted ? 0.0 : sound.sfxVolume * 0.65
    }

    // Dash whoosh (WAV via SoundEffect for low latency)
    SoundEffect {
        id: whooshDash
        source: "../assets/audio/whoosh_dash.wav"
        volume: sound.muted ? 0.0 : sound.sfxVolume * 0.75
    }

    // Block / parry clink
    SoundEffect {
        id: blockClink
        source: "../assets/audio/block.wav"
        volume: sound.muted ? 0.0 : sound.sfxVolume * 0.85
    }

    // K.O. deep boom
    SoundEffect {
        id: koBoom
        source: "../assets/audio/ko.wav"
        volume: sound.muted ? 0.0 : sound.sfxVolume
    }

    // Round start bell
    SoundEffect {
        id: roundBell
        source: "../assets/audio/round_bell.wav"
        volume: sound.muted ? 0.0 : sound.sfxVolume * 0.85
    }

    function playHit(isPunch) {
        if (muted) return
        if (isPunch) {
            var n = 1 + Math.floor(Math.random() * 18)
            hitRandom.source = "../assets/audio/hits/" + n + ".ogg"
            hitRandom.stop()
            hitRandom.play()
            hitPunch.play()
        } else {
            hitKick.stop()
            hitKick.play()
        }
    }

    function playSwing() {
        if (muted) return
        whooshPunch.stop()
        whooshPunch.play()
    }

    function playDash() {
        if (muted) return
        whooshDash.play()
    }

    function playBlock() {
        if (muted) return
        blockClink.play()
    }

    function playRoundBell() {
        if (muted) return
        roundBell.play()
    }

    function playKO() {
        if (muted) return
        koBoom.play()
    }

    function toggleMute() {
        muted = !muted
    }
}
