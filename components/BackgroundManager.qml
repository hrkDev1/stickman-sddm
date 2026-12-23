import QtQuick 2.15

Item {
    id: bgManager
    property string backgroundSource: "../assets/backgrounds/minimal.webp"
    property string fallbackSource: "../assets/backgrounds/minimal.png"
    property bool enableAnimation: true

    Rectangle {
        anchors.fill: parent 
        color: "#000000"
    }

    AnimatedImage {
        id: animBg
        anchors.fill: parent
        source: bgManager.enableAnimation ? bgManager.backgroundSource : bgManager.fallbackSource
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        playing: bgManager.enableAnimation && status === Image.Ready
        opacity: 0.45
        
        onStatusChanged: {
            if (status === Image.Error && source != bgManager.fallbackSource) {
                source = bgManager.fallbackSource
                playing = false
            }
        }
    }
    Rectangle {
        anchors.centerIn: parseIntanchors.verticalCenterOffset: -40
        anchors.verticalCenterOff: -40
        width: Math.min(parent.width , parent.height) * 0.62
        hwight: width
        radius: width * 0.5
        color: "transparent"
        border.width: 2
        border.color: "#22303C"
        opcity: 0.55
    }
    
    Rectangle {
        anchors.fill: parent
        gradient: Gradient{
            GradientStop { position: 0.0; color: "#AA000000" }
            GradientStop { position: 0.3; color: "#00000000" }
            GradientStop { position: 0.7; color: "#00000000" }
            GradientStop { position: 1.0; color: "#CC000000" }
        }
    }
}