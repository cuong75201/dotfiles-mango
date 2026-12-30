import QtQuick
import Quickshell
import Quickshell.Io

Pill {
    id: root

    property int percentage: 0
    property real pendingPercentage: percentage

    icon: "󰃠"
    label: percentage + "%"
    tone: "subtle"
    clickable: true

    function refresh() {
        if (!brightnessProcess.running)
            brightnessProcess.running = true
    }

    function setBrightness(value) {
        pendingPercentage = Math.max(1, Math.min(100, value))
        brightnessDebounce.restart()
    }

    Timer {
        id: brightnessDebounce
        interval: 40
        onTriggered: Quickshell.execDetached([
            "brightnessctl", "set", Math.round(root.pendingPercentage) + "%"
        ])
    }

    Process {
        id: brightnessProcess
        command: ["brightnessctl", "-m"]

        stdout: SplitParser {
            onRead: data => {
                const fields = data.trim().split(",")
                if (fields.length >= 4)
                    root.percentage = Number(fields[3].replace("%", ""))
            }
        }
    }

    Process {
        id: backlightWatcher
        running: true
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]

        stdout: SplitParser {
            onRead: data => {
                if (data.startsWith("UDEV"))
                    root.refresh()
            }
        }
    }

    Component.onCompleted: refresh()
}
