import QtQuick 2.15
import QtQuick.Layouts 1.15

Item {
    id: hud
    height: 92

    property real p1Health: 100
    property real cpuHealth: 100
    property int roundNumber: 1
    property int timerSeconds: 99
    property int p1Wins: 0
    property int cpuWins: 0
    property string p1Name: "PLAYER 1"
    property string cpuName: "CPU (AI)"
    property color cpuAccentColor: "#FF1744"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 40
        anchors.rightMargin: 40
        spacing: 28

        HealthBar {
            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: true
            Layout.preferredWidth: 420
            Layout.preferredHeight: 44
            playerName: hud.p1Name
            health: hud.p1Health
            accentColor: "#00E5FF"
            mirrored: false
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 160
            spacing: 2

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: "ROUND " + hud.roundNumber
                color: "#7B8794"
                font.pixelSize: 11
                font.bold: true
                font.letterSpacing: 1.5
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 12

                // P1 win dots
                Row {
                    spacing: 5
                    Repeater {
                        model: 3
                        Rectangle {
                            width: 8; height: 8; radius: 4
                            color: index < hud.p1Wins ? "#00E5FF" : "transparent"
                            border.width: 1
                            border.color: index < hud.p1Wins ? "#00E5FF" : "#3E4C59"
                        }
                    }
                }

                Text {
                    text: hud.timerSeconds.toString().padStart(2, "0")
                    color: "#FFFFFF"
                    font.pixelSize: 38
                    font.bold: true
                }

                // CPU win dots
                Row {
                    spacing: 5
                    Repeater {
                        model: 3
                        Rectangle {
                            width: 8; height: 8; radius: 4
                            color: index < hud.cpuWins ? "#FF1744" : "transparent"
                            border.width: 1
                            border.color: index < hud.cpuWins ? "#FF1744" : "#3E4C59"
                        }
                    }
                }
            }
        }

        HealthBar {
            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: true
            Layout.preferredWidth: 420
            Layout.preferredHeight: 44
            playerName: hud.cpuName
            health: hud.cpuHealth
            accentColor: hud.cpuAccentColor
            mirrored: true
        }
    }
}