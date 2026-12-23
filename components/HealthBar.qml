import QtQuick 2.15

Item {
    id: bar 
    width: 360
    height: 44
    property string playerName: "PLAYER 1"
    property real health: 100
    property real maxHealth: 100
    property color accentColor: "#00E5FF"
    property bool mirrored: false 

    Text {
        anchors.top: parent.top
        anchors.left: bar.mirrored ? undefined : parent.left
        anchors.right: bar.mirrored ? parent.right : undefined
        text: bar.playerName
        color: bar.accentColor
        font.pixelSize: 13
        font.bold:true
        font.letterSpacing: 1.5
    }
    Rectangle {
        id: track
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 20
        color: "#0C1016"
        border.width: 2
        border.color: bar.accentColor
        radius:2

        Rectangle {
            id: trail
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: bar.mirrored ? undefined : parent.left
            anchors.right: bar.mirrored ? parent.right : undefined
            anchors.margins: 2
            width: Math.max(0 , (parent.width - 4 ) * (bar.health / bar.maxHealth))
            color: "#FFFFFF"
            opacity: 0.45

            Behavior on width {
                NumberAnimation { duration: 480; easing.type: Easing.OutCubic }
            }
        }


        Rectangle {
            id: fill
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: bar.mirrored ? undefined : parent.left
            anchors.right: bar.mirrored ? parent.right : undefined
            anchors.margins: 2
            width: Math.max(0 , (parent.width - 4)* (bar.health / bar.maxHealth))
            color: bar.accentColor

            Behavior on width {
                NumberAnimation { duration: 120 ; easing.type: Easing.OutCubic }
            }

        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: bar.mirrored ? undefined : parent.left
            anchors.right: bar.mirrored ? parent.right : undefined
            anchors.leftMargin: 8
            anchors.rightMargin: 8 
            text: Math.round((bar.health / bar.maxHealth) * 100 ) + "%"
            color: "#FFFFFF"
            font.pixelSize: 11
            font.bold: true
        }
    }
    
}