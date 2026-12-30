import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import "../../theme"

Rectangle {
    id: root

    signal clicked()

    readonly property var players: Mpris.players.values
    readonly property var player: {
        for (const candidate of players) {
            if (candidate.trackTitle && candidate.trackTitle.trim() !== ""
                    && candidate.isPlaying)
                return candidate
        }

        for (const candidate of players) {
            if (candidate.trackTitle && candidate.trackTitle.trim() !== ""
                    && candidate.playbackState === MprisPlaybackState.Paused)
                return candidate
        }

        for (const candidate of players) {
            if (candidate.trackTitle && candidate.trackTitle.trim() !== "")
                return candidate
        }

        return null
    }
    readonly property bool hasPlayer: player !== null
    readonly property string title: {
        if (!player)
            return ""
        return player.trackTitle
    }
    readonly property string statusIcon: {
        if (!player || player.playbackState === MprisPlaybackState.Stopped)
            return ""
        if (player.playbackState === MprisPlaybackState.Paused)
            return ""
        return ""
    }

    readonly property real expandedWidth: Math.min(260,
        Math.max(120, titleText.implicitWidth + 70))

    implicitWidth: expandedWidth
    implicitHeight: 28
    Layout.preferredWidth: hasPlayer ? expandedWidth : 0
    opacity: hasPlayer ? 1 : 0
    scale: hasPlayer ? 1 : 0.78
    transformOrigin: Item.Right
    clip: true
    radius: 9
    color: Colors.surface
    border.color: Colors.secondary
    border.width: 1

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    Behavior on Layout.preferredWidth {
        NumberAnimation {
            duration: 420
            easing.type: Easing.OutBack
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: 300
            easing.type: Easing.OutCubic
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: 420
            easing.type: Easing.OutBack
        }
    }

    RowLayout {
        id: content
        anchors {
            fill: parent
            leftMargin: 11
            rightMargin: 11
        }
        spacing: 7

        Text {
            text: root.statusIcon
            color: root.player && root.player.isPlaying
                ? Colors.primary : Colors.secondary
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10
        }

        Text {
            id: titleText
            Layout.fillWidth: true
            Layout.maximumWidth: 205
            text: root.title
            elide: Text.ElideRight
            color: Colors.textOnSurface
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
        }

        Text {
            visible: root.player && root.player.canTogglePlaying
            text: root.player && root.player.isPlaying ? "" : ""
            color: Colors.primary
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10

            MouseArea {
                anchors.fill: parent
                anchors.margins: -5
                cursorShape: Qt.PointingHandCursor
                onClicked: root.player.togglePlaying()
            }
        }
    }
}
