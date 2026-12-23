import QtQuick 2.15
import QtMultimedia

Item {
    id: audio
    property bool enabled: false
    property real volume: 0.25

    MediaPlayer {
        id: bgm
        source: Qt.resolvedURL()
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput {
            volume: audio.enablees ? audio.volume : 0.0
        }
    }

    function toggle() {
        enabled = !enabled
        if (enabled) bgm.play()
        else bgm.pause()
    }
}