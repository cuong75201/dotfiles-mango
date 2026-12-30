import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../theme"

PopupWindow {
    id: root

    implicitWidth: 360
    implicitHeight: 220
    color: "transparent"
    grabFocus: true

    property string cpuName: "CPU"
    property string gpuName: "GPU"
    property int cores: 0
    property int threads: 0
    property real frequencyGhz: 0
    property int temperature: 0
    property int cpuUsage: 0
    property int memoryUsage: 0
    property int swapUsage: 0
    property real memoryUsedGb: 0
    property real memoryTotalGb: 0
    property real swapUsedGb: 0
    property real swapTotalGb: 0
    property bool vramAvailable: false
    property real vramUsedGb: 0
    property real vramTotalGb: 0
    property int gpuUsage: 0
    property real previousCpuTotal: 0
    property real previousCpuIdle: 0

    function parseLine(line) {
        const separator = line.indexOf("|")
        if (separator < 0)
            return

        const key = line.slice(0, separator)
        const value = line.slice(separator + 1).trim()

        if (key === "cpu_name") cpuName = value
        else if (key === "gpu_name") gpuName = value || "GPU"
        else if (key === "cores") cores = Number(value)
        else if (key === "threads") threads = Number(value)
        else if (key === "freq") frequencyGhz = Number(value) / 1000000
        else if (key === "temp") temperature = Math.round(Number(value))
        else if (key === "vram") {
            const values = value.split(" ").map(Number)
            if (values.length >= 3 && values.every(Number.isFinite) && values[1] > 0) {
                vramUsedGb = values[0] / 1024
                vramTotalGb = values[1] / 1024
                gpuUsage = Math.max(0, Math.min(100, Math.round(values[2])))
                vramAvailable = true
            } else {
                vramAvailable = false
                vramUsedGb = 0
                vramTotalGb = 0
                gpuUsage = 0
            }
        } else if (key === "mem") {
            const values = value.split(" ").map(Number)
            memoryTotalGb = values[0] / 1048576
            memoryUsedGb = (values[0] - values[1]) / 1048576
            memoryUsage = values[0] > 0 ? Math.round(memoryUsedGb / memoryTotalGb * 100) : 0
        } else if (key === "swap") {
            const values = value.split(" ").map(Number)
            swapTotalGb = values[0] / 1048576
            swapUsedGb = (values[0] - values[1]) / 1048576
            swapUsage = values[0] > 0 ? Math.round(swapUsedGb / swapTotalGb * 100) : 0
        } else if (key === "cpu") {
            const values = value.split(" ").map(Number)
            const idle = values[3] + values[4]
            const total = values.reduce((sum, current) => sum + current, 0)
            const totalDelta = total - previousCpuTotal
            const idleDelta = idle - previousCpuIdle

            if (previousCpuTotal > 0 && totalDelta > 0)
                cpuUsage = Math.round((1 - idleDelta / totalDelta) * 100)

            previousCpuTotal = total
            previousCpuIdle = idle
        }
    }

    function refresh() {
        if (!statsProcess.running)
            statsProcess.running = true
    }

    function keepOpen() {
        closeTimer.restart()
    }

    onVisibleChanged: {
        if (visible) {
            refresh()
            closeTimer.restart()
        } else {
            closeTimer.stop()
        }
    }

    Timer {
        id: closeTimer
        interval: 5000
        onTriggered: root.visible = false
    }

    Process {
        id: statsProcess
        command: [
            "sh", "-c",
            "awk -F': ' '/model name/{print \"cpu_name|\" $2; exit}' /proc/cpuinfo; "
                + "printf 'cores|'; lscpu -p=Core,Socket 2>/dev/null | grep -v '^#' | sort -u | wc -l; "
                + "printf 'threads|'; nproc; "
                + "printf 'freq|'; cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq 2>/dev/null || echo 0; "
                + "awk '/^cpu /{printf \"cpu|\"; for(i=2;i<=NF;i++) printf \"%s%s\", $i, (i==NF?\"\\n\":\" \")}' /proc/stat; "
                + "awk '/MemTotal:/{t=$2}/MemAvailable:/{a=$2}/SwapTotal:/{s=$2}/SwapFree:/{f=$2} END{print \"mem|\" t \" \" a; print \"swap|\" s \" \" f}' /proc/meminfo; "
                + "printf 'temp|'; sensors 2>/dev/null | awk '/Package id 0:/{gsub(/[+°C]/,\"\",$4); print $4; exit}'; "
                + "printf 'gpu_name|'; lspci 2>/dev/null | awk -F': ' '/VGA compatible controller.*NVIDIA/{print $2; found=1; exit} /VGA compatible controller/{gpu=$2} END{if (!found && gpu) print gpu}'; "
                + "if command -v nvidia-smi >/dev/null 2>&1; then nvidia-smi --query-gpu=memory.used,memory.total,utilization.gpu --format=csv,noheader,nounits 2>/dev/null | awk -F', *' '/^[0-9]+,/{print \"vram|\" $1 \" \" $2 \" \" $3; found=1; exit} END{if (!found) print \"vram|0 0 0\"}'; else printf 'vram|0 0 0\\n'; fi"
        ]

        stdout: SplitParser {
            onRead: data => root.parseLine(data.trim())
        }
    }

    Timer {
        interval: 1500
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: Colors.surface
        border.color: Colors.secondary
        border.width: 1

        HoverHandler {
            onHoveredChanged: {
                if (hovered)
                    closeTimer.stop()
                else if (root.visible)
                    closeTimer.restart()
            }
        }

        ColumnLayout {
            anchors {
                fill: parent
                margins: 14
            }
            spacing: 8

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "󰍛  Hardware Monitor"
                    color: Colors.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "Normal  (" + root.temperature + "°C)"
                    color: Colors.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10
                }
            }

            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Colors.secondary }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: root.cpuName; color: Colors.textOnSurface; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
                    Text { text: root.cpuUsage + "%"; color: Colors.primary; font.pixelSize: 10; font.bold: true }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 5; radius: 3; color: Colors.secondary
                    Rectangle { width: parent.width * root.cpuUsage / 100; height: parent.height; radius: parent.radius; color: Colors.primary }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: root.cores + " Cores / " + root.threads + " Threads"; color: Colors.secondary; font.pixelSize: 9 }
                    Item { Layout.fillWidth: true }
                    Text { text: root.frequencyGhz.toFixed(2) + " GHz"; color: Colors.secondary; font.pixelSize: 9 }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "DDR Memory"; color: Colors.textOnSurface; font.pixelSize: 10; Layout.fillWidth: true }
                    Text { text: root.memoryUsage + "%  (" + root.memoryUsedGb.toFixed(1) + " GiB)"; color: Colors.primary; font.pixelSize: 10; font.bold: true }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 5; radius: 3; color: Colors.secondary
                    Rectangle { width: parent.width * root.memoryUsage / 100; height: parent.height; radius: parent.radius; color: Colors.primary }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Free: " + Math.max(0, root.memoryTotalGb - root.memoryUsedGb).toFixed(1) + " GiB / " + root.memoryTotalGb.toFixed(1) + " GiB"; color: Colors.secondary; font.pixelSize: 9 }
                    Item { Layout.fillWidth: true }
                    Text { text: "Swap: " + root.swapUsedGb.toFixed(1) + " / " + root.swapTotalGb.toFixed(1) + " GiB"; color: Colors.secondary; font.pixelSize: 9 }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: root.gpuName; color: Colors.textOnSurface; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
                    Text {
                        text: root.vramAvailable
                            ? "VRAM " + root.vramUsedGb.toFixed(1) + " / " + root.vramTotalGb.toFixed(1) + " GiB"
                            : "VRAM N/A"
                        color: Colors.primary
                        font.pixelSize: 10
                        font.bold: true
                    }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 5; radius: 3; color: Colors.secondary
                    Rectangle {
                        width: parent.width * (root.vramAvailable && root.vramTotalGb > 0
                            ? root.vramUsedGb / root.vramTotalGb
                            : 0)
                        height: parent.height
                        radius: parent.radius
                        color: Colors.primary
                    }
                }
                Text {
                    text: root.vramAvailable ? "GPU usage: " + root.gpuUsage + "%" : "NVIDIA driver unavailable"
                    color: Colors.secondary
                    font.pixelSize: 9
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
