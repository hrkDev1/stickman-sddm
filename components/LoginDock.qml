
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15


Rectangle {
    id: dock

    width: Math.min(parent.width * 0.78, 1000)
    height: 64
    radius: 10
    color: "#CC0B0F14"
    border.width: 1
    border.color: dock.dockActive ? "#00E5FF" : "#26323F"

    property bool dockActive: false
    property string errorMessage: ""

    signal requestGameFocus()
    signal requestDockFocus()
    signal userSelected(string userName)
    signal sessionSelected(string sessionName)
    signal loginSubmitted()

    function submitLogin() {
        var userIndex = userCombo.currentIndex >= 0
                      ? userCombo.currentIndex
                      : userModel.lastIndex

        var sessionIndex = sessionCombo.currentIndex >= 0
                         ? sessionCombo.currentIndex
                         : sessionModel.lastIndex

        if (userIndex < 0 || sessionIndex < 0) {
            dock.errorMessage = "No user or session available"
            return
        }

        var userName = userModel.data(
            userModel.index(userIndex, 0),
            Qt.UserRole + 1
        )

        if (!userName || passwordField.text.length === 0) {
            dock.errorMessage = "Enter your password"
            focusPassword()
            return
        }

        dock.errorMessage = ""
        dock.loginSubmitted()
        sddm.login(userName, passwordField.text, sessionIndex)
    }

    function focusPassword() {
        passwordField.forceActiveFocus()
    }

    function clearError() {
        dock.errorMessage = ""
    }

    Behavior on border.color {
        ColorAnimation { duration: 150 }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 12

        // USER SELECTOR
        ComboBox {
            id: userCombo

            Layout.preferredWidth: 160
            Layout.preferredHeight: 38

            model: userModel
            textRole: "name"

            currentIndex: userModel.lastIndex >= 0
                          ? userModel.lastIndex : 0
            onActivated: {
                dock.userSelected(userCombo.currentText)
                dock.focusPassword()
            }
            Component.onCompleted: {
                if (userCombo.currentText !== "")
                dock.userSelected(userCombo.currentText)
            }

            font.pixelSize: 13
            font.family: "JetBrains Mono"


            contentItem: Text {
                leftPadding: 12
                rightPadding: 32
                text: userCombo.displayText
                color: "#D8E8E8"
                font: userCombo.font
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            indicator: Text {
                text: "⌄"
                color: "#55DCE5"
                font.pixelSize: 20
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
            }

            background: Rectangle {
                color: "#080B0D"
                radius: 5
                border.width: 1
                border.color: userCombo.activeFocus
                              ? "#55DCE5" : "#263B40"
            }

            popup: Popup {
                y: -implicitHeight - 5
                width: userCombo.width
                implicitHeight: Math.min(contentItem.implicitHeight + 8, 220)
                padding: 4

                background: Rectangle {
                    color: "#080B0D"
                    radius: 5
                    border.width: 1
                    border.color: "#31545A"
                }

                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: userCombo.delegateModel
                    currentIndex: userCombo.highlightedIndex
                    ScrollIndicator.vertical: ScrollIndicator {}
                }
            }

            delegate: ItemDelegate {
                width: userCombo.width
                height: 38

                highlighted: userCombo.highlightedIndex === index

                contentItem: Text {
                    text: userCombo.textAt(index)
                    color: highlighted ? "#55DCE5" : "#A9B9BC"
                    font.pixelSize: 13
                    font.family: "JetBrains Mono"
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 10
                }

                background: Rectangle {
                    color: highlighted ? "#14272B" : "transparent"
                    radius: 3
                }
            }
        }

        TextField {
            id: passwordField

            Layout.fillWidth: true
            Layout.preferredHeight: 38

            echoMode: TextInput.Password
            placeholderText: "Password..."
            placeholderTextColor: "#5E6B78"
            color: "#FFFFFF"
            font.pixelSize: 14

            verticalAlignment: Text.AlignVCenter
            leftPadding: 12
            rightPadding: 12

            onActiveFocusChanged: {
                if (activeFocus)
                    dock.requestDockFocus()
            }

            onTextEdited: dock.clearError()

            Keys.onReturnPressed: dock.submitLogin()
            Keys.onEnterPressed: dock.submitLogin()
            Keys.onEscapePressed: dock.requestGameFocus()

            background: Rectangle {
                color: "#080B0D"
                radius: 5
                border.width: 1
                border.color: dock.errorMessage !== ""
                              ? "#FF1744"
                              : (passwordField.activeFocus
                                 ? "#55DCE5" : "#263B40")
            }
        }

        ComboBox {
            id: sessionCombo

            Layout.preferredWidth: 180
            Layout.preferredHeight: 38
            onActivated: {
                dock.focusPassword()
                dock.sessionSelected(sessionCombo.currentText)
            }
            Component.onCompleted: {
                if (sessionCombo.currentText !== ""){
                    dock.sessionSelected(sessionCombo.currentText)
                }
            }

            model: sessionModel
            textRole: "name"

            currentIndex: sessionModel.lastIndex >= 0
                          ? sessionModel.lastIndex : 0

            font.pixelSize: 13
            font.family: "JetBrains Mono"


            contentItem: Text {
                leftPadding: 12
                rightPadding: 32
                text: sessionCombo.displayText
                color: "#D8E8E8"
                font: sessionCombo.font
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            indicator: Text {
                text: "⌄"
                color: "#55DCE5"
                font.pixelSize: 20
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
            }

            background: Rectangle {
                color: "#080B0D"
                radius: 5
                border.width: 1
                border.color: sessionCombo.activeFocus
                              ? "#55DCE5" : "#263B40"
            }

            popup: Popup {
                y: -implicitHeight - 5
                width: sessionCombo.width
                implicitHeight: Math.min(contentItem.implicitHeight + 8, 220)
                padding: 4

                background: Rectangle {
                    color: "#080B0D"
                    radius: 5
                    border.width: 1
                    border.color: "#31545A"
                }

                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: sessionCombo.delegateModel
                    currentIndex: sessionCombo.highlightedIndex
                    ScrollIndicator.vertical: ScrollIndicator {}
                }
            }

            delegate: ItemDelegate {
                width: sessionCombo.width
                height: 38

                highlighted: sessionCombo.highlightedIndex === index

                contentItem: Text {
                    text: sessionCombo.textAt(index)
                    color: highlighted ? "#55DCE5" : "#A9B9BC"
                    font.pixelSize: 13
                    font.family: "JetBrains Mono"
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 10
                }

                background: Rectangle {
                    color: highlighted ? "#14272B" : "transparent"
                    radius: 3
                }
            }
        }

        Button {
            id: loginBtn

            Layout.preferredWidth: 96
            Layout.preferredHeight: 38

            text: "SIGN IN"
            onClicked: dock.submitLogin()

            contentItem: Text {
                text: loginBtn.text
                color: "#55DCE5"
                font.pixelSize: 12
                font.bold: true
                font.letterSpacing: 1
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                color: loginBtn.down ? "#003B46"
                      : loginBtn.hovered ? "#002B33"
                      : "#0A1E24"

                radius: 6
                border.color: "#55DCE5"
                border.width: 1
            }
        }

        Text {
            text: dock.dockActive ? "[ESC] PLAY" : "[ESC] LOGIN"
            color: "#7B8794"
            font.pixelSize: 11
            Layout.alignment: Qt.AlignVCenter
        }
    }
    
    Text {
        anchors.bottom: parent.top
        anchors.bottomMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter

        text: dock.errorMessage
        color: "#FF1744"
        font.pixelSize: 12
        font.bold: true
        visible: dock.errorMessage !== ""
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            dock.errorMessage = "Authentication failed. Try again"
            passwordField.text = ""
            dock.focusPassword()
        }

        function onLoginSucceeded() {
            arena.triggerLoginClash()
            dock.errorMessage = ""
        }
    }
}