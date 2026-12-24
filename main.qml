
import QtQuick 2.15
import QtQuick.Layouts 1.15
import "components"

Rectangle {
    id: root

    width: 1920
    height: 1080
    color: "#000000"

    property bool gameHasFocus: false
    property string currentTime: Qt.formatTime(new Date(), "hh:mm AP")
    property string currentDate: Qt.formatDate(new Date(), "dddd, MMM d, yyyy")

    function setFocusToGame() {
        root.gameHasFocus = true
        arenaFocus.forceActiveFocus()
        arena.setDemoMode(false)
    }

    function setFocusToDock() {
        root.gameHasFocus = false
        arena.setmoveLeft(false)
        arena.setmoveRight(false)
        arena.setCrouch(false)
        arena.setBlock(false)
        arena.setDemoMode(true)
        loginDock.focusPassword()
    }

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            var now = new Date()
            root.currentTime = Qt.formatTime(now, "hh:mm AP")
            root.currentDate = Qt.formatDate(now, "dddd, MMM d, yyyy")
        }
    }

    Text {
        anchors.top: parent.top
        anchors.topMargin: 16
        anchors.horizontalCenter: parent.horizontalCenter

        text: "STICK FIGHT"
        color: "#E0E6ED"
        font.pixelSize: 15
        font.bold: true
        font.letterSpacing: 3
    }

    FocusScope {
        id: arenaFocus

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: loginDock.top
        anchors.bottomMargin: 20

        focus: root.gameHasFocus

        MouseArea {
            anchors.fill: parent
            onClicked: root.setFocusToGame()
        }

        Keys.onEscapePressed: root.setFocusToDock()

        Keys.onPressed: {
            if (event.isAutoRepeat) return
            if (event.key === Qt.Key_Shift || ((event.modifiers & Qt.ShiftModifier) && (event.key === Qt.Key_A || event.key === Qt.Key_D))) {
                arena.triggerDash()
                event.accepted = true
            } else if (event.key === Qt.Key_A || event.key === Qt.Key_Left) {
                arena.setmoveLeft(true)
                event.accepted = true
            } else if (event.key === Qt.Key_D || event.key === Qt.Key_Right) {
                arena.setmoveRight(true)
                event.accepted = true
            } else if (event.key === Qt.Key_W || event.key === Qt.Key_Up || event.key === Qt.Key_Space) {
                arena.triggerJump()
                event.accepted = true
            } else if (event.key === Qt.Key_S || event.key === Qt.Key_Down) {
                arena.setCrouch(true)
                event.accepted = true
            } else if (event.key === Qt.Key_J) {
                arena.triggerAttack("punch")
                event.accepted = true
            } else if (event.key === Qt.Key_K) {
                arena.triggerAttack("kick")
                event.accepted = true
            } else if (event.key === Qt.Key_L) {
                arena.setBlock(true)
                event.accepted = true
            } else if (event.key === Qt.Key_M) {
                arena.toggleMute()
                event.accepted = true
            }
        }
        
        Keys.onReleased: {
            if (event.isAutoRepeat) return
            if (event.key === Qt.Key_A || event.key === Qt.Key_Left) {
                arena.setmoveLeft(false)
                event.accepted = true
            } else if (event.key === Qt.Key_D || event.key === Qt.Key_Right) {
                arena.setmoveRight(false)
                event.accepted = true
            } else if (event.key === Qt.Key_S || event.key === Qt.Key_Down) {
                arena.setCrouch(false)
                event.accepted = true
            } else if (event.key === Qt.Key_L) {
                arena.setBlock(false)
                event.accepted = true
            }
        }

        GameHud {
            id : gameHud
            anchors.top: parent.top
            anchors.topMargin: 44
            anchors.left: parent.left
            anchors.right: parent.right
            height: 92
        }

        Arena {
            id: arena
            anchors.top: gameHud.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom

            onHealthChanged: {
                gameHud.p1Health = p1Hp
                gameHud.cpuHealth = cpuHp
            }
            onRoundUpdated: function(roundNum, timerSec, p1W, cpuW, bannerText) {
                gameHud.roundNumber = roundNum
                gameHud.timerSeconds = timerSec
                gameHud.p1Wins = p1W
                gameHud.cpuWins = cpuW
                roundBanner.text = bannerText
            }
            onFighterChanged: {
                gameHud.cpuName = fighterName
                gameHud.cpuAccentColor = accentColor
            }
        }

        Text {
            id: roundBanner
            anchors.centerIn: arena
            color: "#FFFFFF"
            font.pixelSize: 42
            font.bold: true
            font.letterSpacing: 4
            visible: text !== ""
        }

        Rectangle {
            anchors.top: gameHud.bottom
            anchors.topMargin: 12
            anchors.horizontalCenter: parent.horizontalCenter
            width: focusLabel.implicitWidth + 24
            height: 26
            radius: 13
            color: "#111820"
            border.width: 1
            border.color: root.gameHasFocus ? "#00E5FF" : "#26323F"

            Text {
                id: focusLabel
                anchors.centerIn: parent

                text: root.gameHasFocus
                    ? "GAME CONTROLS ACTIVE  •  [ESC] FOR LOGIN"
                    : "LOGIN ACTIVE  •  CLICK ARENA TO PLAY"

                color: root.gameHasFocus ? "#00E5FF" : "#7B8794"
                font.pixelSize: 11
                font.letterSpacing: 1
            }
        }
    }

    LoginDock {
        id:loginDock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: bottomBar.top
        anchors.bottomMargin: 18
        dockActive: !root.gameHasFocus
        onRequestGameFocus: root.setFocusToGame()
        onRequestDockFocus: root.gameHasFocus = false
        onUserSelected: {
            arena.onUserSelected()
            arena.setUserName(userName)
            gameHud.p1Name = userName.toUpperCase()
        }
        onSessionSelected: arena.setSession(sessionName)
        onLoginSubmitted: arena.triggerLoginClash()
    }

    Item {
        id: bottomBar

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        height: 36

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right

            height: 1
            color: "#141C24"
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.verticalCenter: parent.verticalCenter

            text: "A/D: Move  |  W/Space: Jump  |  S: Crouch  |  J: Punch  |  K: Kick  |  L: Block  |  Shift: Dash"

            color: "#5E6B78"
            font.pixelSize: 11
        }

        RowLayout {
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter

            spacing: 18

            Text {
                text: "AI: " + arena.aiDifficulty.toUpperCase()
                color: diffMouse.containsMouse ? "#00E5FF" : "#7B8794"
                font.pixelSize: 11

                MouseArea {
                    id: diffMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        arena.aiDifficulty = arena.aiDifficulty === "easy" ? "normal"
                                           : (arena.aiDifficulty === "normal" ? "hard" : "easy")
                    }
                }
            }

            Text {
                text: !arena.muted ? "[M] MUSIC: ON" : "[M] MUSIC: OFF"
                color: !arena.muted ? "#00E5FF" : "#7B8794"
                font.pixelSize: 11
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: arena.toggleMute()
                }
            }

            Text {
                text: "Shutdown"
                color: shutdownMouse.containsMouse ? "#FF1744" : "#7B8794"
                font.pixelSize: 11
                visible: sddm.canPowerOff

                MouseArea {
                    id: shutdownMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: sddm.powerOff()
                }
            }

            Text {
                text: "Restart"
                color: rebootMouse.containsMouse ? "#00E5FF" : "#7B8794"
                font.pixelSize: 11
                visible: sddm.canReboot

                MouseArea {
                    id: rebootMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: sddm.reboot()
                }
            }

            Text {
                text: root.currentTime + "  •  " + root.currentDate
                color: "#7B8794"
                font.pixelSize: 11
            }
        }
    }

    Component.onCompleted: {
        root.setFocusToDock()
    }
    function boo() {
        prinf("bhooo bhoooo miyauuuu miyauuuu ")
    }
}