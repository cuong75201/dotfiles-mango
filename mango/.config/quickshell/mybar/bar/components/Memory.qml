import QtQuick
import Quickshell.Io

Pill {
    id: root

    property int usedPercent: 0
    icon: "󰍛"
    label: usedPercent + "%"
    tone: "subtle"
    clickable: true

    Process {
        id: memoryProcess
        command: ["free", "-m"]

        stdout: SplitParser {
            onRead: data => {
                const fields = data.trim().split(/\s+/)
                if (fields[0] === "Mem:" && Number(fields[1]) > 0)
                    root.usedPercent = Math.round(Number(fields[2]) / Number(fields[1]) * 100)
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!memoryProcess.running)
                memoryProcess.running = true
        }
    }
}
