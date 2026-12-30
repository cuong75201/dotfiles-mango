import QtQuick
import Quickshell.Io

Pill {
    id: root

    property string percentage: "--"

    icon: "󰁹"
    label: percentage + (percentage === "--" ? "" : "%")
    tone: "subtle"

    Process {
        id: batteryProcess
        command: [
            "sh", "-c",
            "for file in /sys/class/power_supply/BAT*/capacity; do "
                + "[ -f \"$file\" ] && read -r value < \"$file\" && "
                + "printf '%s\\n' \"$value\" && exit; done; printf '%s\\n' --"
        ]

        stdout: SplitParser {
            onRead: data => root.percentage = data.trim()
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!batteryProcess.running)
                batteryProcess.running = true
        }
    }
}
