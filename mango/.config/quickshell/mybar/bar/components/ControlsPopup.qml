import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../../theme"

PanelWindow {
    id: root

    property var audioControl
    property var brightnessControl
    property int barHeight: 40

    implicitWidth: 290
    implicitHeight: 142
    color: "transparent"
    visible: false
    focusable: true
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay

    anchors {
        top: true
        right: true
    }

    margins {
        top: root.barHeight + 6
        right: 8
    }

    function syncValues() {
        if (audioControl && audioControl.audio && !volumeDrag.pressed)
            volumeSlider.value = audioControl.audio.volume

        if (brightnessControl && !brightnessDrag.pressed)
            brightnessSlider.value = brightnessControl.percentage / 100
    }

    function keepOpen() {
        closeTimer.restart()
    }

    onVisibleChanged: {
        if (visible) {
            syncValues()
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

    Connections {
        target: root.audioControl ? root.audioControl.audio : null
        function onVolumesChanged() { root.syncValues() }
        function onMutedChanged() { root.syncValues() }
    }

    Connections {
        target: root.brightnessControl
        function onPercentageChanged() { root.syncValues() }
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
                margins: 16
            }
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: root.audioControl && root.audioControl.muted ? "󰝟" : ""
                    color: Colors.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 16
                }

                Item {
                    id: volumeSlider
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    property real value: 0

                    Rectangle {
                        anchors {
                            left: parent.left
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                            leftMargin: 8
                            rightMargin: 8
                        }
                        height: 5
                        radius: 3
                        color: Colors.secondary

                        Rectangle {
                            width: volumeSlider.value * parent.width
                            height: parent.height
                            radius: parent.radius
                            color: Colors.primary
                        }
                    }

                    Rectangle {
                        x: 8 + volumeSlider.value * (volumeSlider.width - 16) - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        radius: 8
                        color: Colors.primary
                    }

                    MouseArea {
                        id: volumeDrag
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        preventStealing: true

                        function updateValue(mouseX) {
                            volumeSlider.value = Math.max(0, Math.min(1,
                                (mouseX - 8) / (volumeSlider.width - 16)))

                            if (root.audioControl && root.audioControl.audio)
                                root.audioControl.audio.volume = volumeSlider.value
                            root.keepOpen()
                        }

                        onPressed: mouse => updateValue(mouse.x)
                        onPositionChanged: mouse => {
                            if (pressed)
                                updateValue(mouse.x)
                        }
                        onReleased: mouse => updateValue(mouse.x)
                    }
                }

                Text {
                    Layout.preferredWidth: 36
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(volumeSlider.value * 100) + "%"
                    color: Colors.textOnSurface
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: "󰃠"
                    color: Colors.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 16
                }

                Item {
                    id: brightnessSlider
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    property real value: 0.5

                    Rectangle {
                        anchors {
                            left: parent.left
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                            leftMargin: 8
                            rightMargin: 8
                        }
                        height: 5
                        radius: 3
                        color: Colors.secondary

                        Rectangle {
                            width: brightnessSlider.value * parent.width
                            height: parent.height
                            radius: parent.radius
                            color: Colors.primary
                        }
                    }

                    Rectangle {
                        x: 8 + brightnessSlider.value
                            * (brightnessSlider.width - 16) - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        radius: 8
                        color: Colors.primary
                    }

                    MouseArea {
                        id: brightnessDrag
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        preventStealing: true

                        function updateValue(mouseX) {
                            brightnessSlider.value = Math.max(0.01, Math.min(1,
                                (mouseX - 8) / (brightnessSlider.width - 16)))

                            if (root.brightnessControl)
                                root.brightnessControl.setBrightness(brightnessSlider.value * 100)
                            root.keepOpen()
                        }

                        onPressed: mouse => updateValue(mouse.x)
                        onPositionChanged: mouse => {
                            if (pressed)
                                updateValue(mouse.x)
                        }
                        onReleased: mouse => updateValue(mouse.x)
                    }
                }

                Text {
                    Layout.preferredWidth: 36
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(brightnessSlider.value * 100) + "%"
                    color: Colors.textOnSurface
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }
            }
        }
    }
}
