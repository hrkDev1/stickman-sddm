import QtQuick 2.15

Item {
    id: controller 

    property string combatState: "idle"
    property int p1Action: 0
    property int p2Action:0
    property bool p1Glow: false
    property bool p2Glow: false

    signal clashFinished()

    Timer{
        id:sparScheduler
        interval: 5000
        running: controller.combatState === "idle"
        repeat: true
        onTriggered: {
            interval = 5000 + Math.random() * 5000
            controller.triggerSpar()
        }
    }

    Timer {
        id: actionResetTimer
        interval: 650
        repeat: false
        onTriggered: {
            controller.p1Action = 0
            controller.p2Action = 0
            if (controller.combatState == "spar"){
                controller.combatState = "idle"
            }
        }
    }

    Timer {
        id: clashTimer
        interval: 900
        repeat: false
        onTriggered: {
            controller.clashFinished()
        }
    }

    function  triggerSpar(){
        combatState = "spar"
        var move = Math.floor(Math.random() * 3)
        if (move==0){
            p1Action=1
            p2Action=3
        
        } else if(move ===1) {
            p1Action=4
            p2Action=2
        } else{
            p1Action=2
            p2Action=3
        }
        actionResetTimer.restart()
    }

    function highlightUserSelection() {
        p1Glow = true
        p2Glow = false
        selectionGlowReset.restart()

    }
    function highlightSessionSelection(){
        p2Glow = true
        p1Glow = false
        selectionGlowReset.restart()
    }

    Timer {
        id: selectionGlowReset
        interval: 1200
        onTriggered:{
            controller.p1Glow = false
            controller.p2Glow = false
        }
    }

    function playLoginClash() {
        combatState = "login_clash"
        sparScheduler.stop()
        p1Action = 2 
        p2Action = 1
        p1Glow = true
        p2Glow = true
        clashTimer.restart()
    }
}


