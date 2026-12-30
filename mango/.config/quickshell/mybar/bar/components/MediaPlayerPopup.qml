import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import "../../theme"

PopupWindow {
    id: root

    property var player
    property real shownPosition: player ? player.position : 0
    property real visualPhase: 0
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property real audioPeak: Math.max(0, Math.min(1, peakMonitor.peak))

    implicitWidth: 370
    implicitHeight: 320
    color: "transparent"
    grabFocus: true

    function toggle() {
        if (!player) {
            visible = false
            return
        }
        visible = !visible
    }

    function keepOpen() {
        closeTimer.restart()
    }

    function formatTime(seconds) {
        const safe = Math.max(0, Math.floor(seconds || 0))
        const minutes = Math.floor(safe / 60)
        const remainder = safe % 60
        return minutes + ":" + (remainder < 10 ? "0" : "") + remainder
    }

    function stateLabel() {
        if (!player || player.playbackState === MprisPlaybackState.Stopped)
            return "■ STOPPED"
        if (player.playbackState === MprisPlaybackState.Paused)
            return "Ⅱ PAUSED"
        return "● PLAYING"
    }

    function seekAt(mouseX, width) {
        if (!player || !player.positionSupported || !player.lengthSupported || player.length <= 0)
            return
        player.position = Math.max(0, Math.min(player.length, mouseX / width * player.length))
        shownPosition = player.position
        keepOpen()
    }

    onVisibleChanged: {
        if (visible) {
            shownPosition = player ? player.position : 0
            closeTimer.restart()
        } else {
            closeTimer.stop()
        }
    }

    onPlayerChanged: {
        if (!player)
            visible = false
    }

    IpcHandler {
        target: "media"

        function toggle(): void {
            root.toggle()
        }
    }

    Timer {
        id: closeTimer
        interval: 5000
        onTriggered: root.visible = false
    }

    Timer {
        interval: 100
        running: root.visible && root.player
        repeat: true
        onTriggered: root.shownPosition = root.player.position
    }

    Timer {
        interval: 75
        running: root.visible
        repeat: true
        onTriggered: {
            root.visualPhase += 0.32
            const playing = root.player && root.player.isPlaying
            const peak = playing ? Math.pow(root.audioPeak, 0.62) : 0

            for (let i = 0; i < spectrumBars.count; ++i) {
                const bar = spectrumBars.itemAt(i)
                if (!bar)
                    continue

                const wave = 0.55 + 0.45 * Math.abs(Math.sin(root.visualPhase + i * 0.72))
                const variation = 0.55 + Math.random() * 0.45
                bar.targetHeight = 3 + peak * wave * variation * (12 + (i % 4) * 3)
            }
        }
    }

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    PwNodePeakMonitor {
        id: peakMonitor
        node: root.sink
        enabled: root.visible && root.player && root.player.isPlaying
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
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
            anchors { fill: parent; margins: 16 }
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: ""
                    color: Colors.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 14
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    Text {
                        text: "MEDIA CONTROLLER"
                        color: Colors.textOnSurface
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    Text {
                        text: root.player ? root.player.identity : ""
                        color: Colors.secondary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 8
                    }
                }
                Rectangle {
                    implicitWidth: stateText.implicitWidth + 14
                    implicitHeight: 20
                    radius: 7
                    color: Colors.primary
                    Text {
                        id: stateText
                        anchors.centerIn: parent
                        text: root.stateLabel()
                        color: Colors.background
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 8
                        font.bold: true
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Colors.secondary }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    Layout.preferredWidth: 72
                    Layout.preferredHeight: 72
                    radius: 10
                    color: Colors.background
                    clip: true

                    Image {
                        id: coverArt
                        anchors.fill: parent
                        source: root.player ? root.player.trackArtUrl : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !coverArt.source || coverArt.status === Image.Error
                        text: ""
                        color: Colors.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 24
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        Layout.fillWidth: true
                        text: root.player ? root.player.trackTitle : ""
                        color: Colors.textOnSurface
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 14
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.player ? (root.player.trackArtist || root.player.trackAlbum) : ""
                        color: Colors.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                    Rectangle {
                        implicitWidth: qualityText.implicitWidth + 12
                        implicitHeight: 20
                        radius: 6
                        color: Colors.background
                        border.color: Colors.secondary
                        Text {
                            id: qualityText
                            anchors.centerIn: parent
                            text: root.player && root.player.trackAlbum ? root.player.trackAlbum : "MPRIS"
                            color: Colors.secondary
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 8
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 24

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Repeater {
                        id: spectrumBars
                        model: 18
                        Rectangle {
                            property real targetHeight: 3
                            width: 3
                            height: targetHeight
                            radius: 2
                            color: index % 3 === 0 ? Colors.primary : Colors.secondary
                            anchors.verticalCenter: parent.verticalCenter

                            Behavior on height {
                                NumberAnimation {
                                    duration: 85
                                    easing.type: Easing.OutQuad
                                }
                            }
                        }
                    }
                }
            }

            Item {
                id: progress
                Layout.fillWidth: true
                Layout.preferredHeight: 20
                Rectangle {
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                    height: 5
                    radius: 3
                    color: Colors.background
                    Rectangle {
                        width: root.player && root.player.length > 0
                            ? parent.width * Math.min(1, root.shownPosition / root.player.length) : 0
                        height: parent.height
                        radius: parent.radius
                        color: Colors.primary

                        Behavior on width {
                            NumberAnimation {
                                duration: 110
                                easing.type: Easing.Linear
                            }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onPressed: mouse => root.seekAt(mouse.x, width)
                    onPositionChanged: mouse => { if (pressed) root.seekAt(mouse.x, width) }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { text: root.formatTime(root.shownPosition); color: Colors.secondary; font.pixelSize: 8 }
                Item { Layout.fillWidth: true }
                Text { text: root.formatTime(root.player ? root.player.length : 0); color: Colors.secondary; font.pixelSize: 8 }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 22

                Text {
                    text: ""; color: root.player && root.player.canGoPrevious ? Colors.textOnSurface : Colors.secondary
                    font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13
                    MouseArea { anchors.fill: parent; anchors.margins: -7; enabled: root.player && root.player.canGoPrevious; cursorShape: Qt.PointingHandCursor; onClicked: { root.player.previous(); root.keepOpen() } }
                }
                Rectangle {
                    implicitWidth: 42; implicitHeight: 42; radius: 21; color: Colors.primary
                    Text { anchors.centerIn: parent; text: root.player && root.player.isPlaying ? "" : ""; color: Colors.background; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 14 }
                    MouseArea { anchors.fill: parent; enabled: root.player && root.player.canTogglePlaying; cursorShape: Qt.PointingHandCursor; onClicked: { root.player.togglePlaying(); root.keepOpen() } }
                }
                Text {
                    text: ""; color: Colors.textOnSurface
                    font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11
                    MouseArea { anchors.fill: parent; anchors.margins: -7; enabled: root.player && root.player.canControl; cursorShape: Qt.PointingHandCursor; onClicked: { root.player.stop(); root.keepOpen() } }
                }
                Text {
                    text: ""; color: root.player && root.player.canGoNext ? Colors.textOnSurface : Colors.secondary
                    font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13
                    MouseArea { anchors.fill: parent; anchors.margins: -7; enabled: root.player && root.player.canGoNext; cursorShape: Qt.PointingHandCursor; onClicked: { root.player.next(); root.keepOpen() } }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 9
                Text { text: ""; color: Colors.secondary; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
                Item {
                    id: volumeBar
                    Layout.fillWidth: true
                    Layout.preferredHeight: 18
                    Rectangle {
                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                        height: 5; radius: 3; color: Colors.background
                        Rectangle { width: parent.width * (root.audio ? Math.max(0, Math.min(1, root.audio.volume)) : 0); height: parent.height; radius: parent.radius; color: Colors.primary }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.audio !== null
                        cursorShape: Qt.PointingHandCursor
                        function setVolume(mouseX) { root.audio.volume = Math.max(0, Math.min(1, mouseX / width)); root.keepOpen() }
                        onPressed: mouse => setVolume(mouse.x)
                        onPositionChanged: mouse => { if (pressed) setVolume(mouse.x) }
                    }
                }
                Text { text: Math.round((root.audio ? root.audio.volume : 0) * 100) + "%"; color: Colors.secondary; font.pixelSize: 8 }
            }
        }
    }
}
