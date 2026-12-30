import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"

PopupWindow {
    id: root

    property string kind: "audio"
    property var control
    property real sliderValue: 0

    readonly property bool isAudio: kind === "audio"
    readonly property string displayIcon: isAudio
        ? (control && control.muted ? "󰝟" : "")
        : "󰃠"

    implicitWidth: 270
    implicitHeight: 82
    color: "transparent"
    grabFocus: true

    function sourceValue() {
        if (!control)
            return 0

        if (isAudio)
            return control.audio ? control.audio.volume : 0

        return control.percentage / 100
    }

    function syncValue() {
        if (!sliderDrag.pressed)
            sliderValue = sourceValue()
    }

    function applyValue(value) {
        sliderValue = Math.max(isAudio ? 0 : 0.01, Math.min(1, value))

        if (!control)
            return

        if (isAudio && control.audio)
            control.audio.volume = sliderValue
        else if (!isAudio)
            control.setBrightness(sliderValue * 100)
    }

    function toggle() {
        if (visible) {
            visible = false
        } else {
            syncValue()
            visible = true
            closeTimer.restart()
        }
    }

    function keepOpen() {
        closeTimer.restart()
    }

    onVisibleChanged: {
        if (visible) {
            syncValue()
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
        target: root.isAudio && root.control ? root.control.audio : null
        ignoreUnknownSignals: true
        function onVolumesChanged() { root.syncValue() }
        function onMutedChanged() { root.syncValue() }
    }

    Connections {
        target: !root.isAudio ? root.control : null
        ignoreUnknownSignals: true
        function onPercentageChanged() { root.syncValue() }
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

        RowLayout {
            anchors {
                fill: parent
                margins: 16
            }
            spacing: 10

            Text {
                text: root.displayIcon
                color: Colors.primary
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 16
            }

            Item {
                id: slider
                Layout.fillWidth: true
                Layout.preferredHeight: 32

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
                        width: root.sliderValue * parent.width
                        height: parent.height
                        radius: parent.radius
                        color: Colors.primary
                    }
                }

                Rectangle {
                    x: 8 + root.sliderValue * (slider.width - 16) - width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 16
                    radius: 8
                    color: Colors.primary
                }

                MouseArea {
                    id: sliderDrag
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    preventStealing: true

                    function updateValue(mouseX) {
                        root.applyValue((mouseX - 8) / (slider.width - 16))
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
                Layout.preferredWidth: 38
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.sliderValue * 100) + "%"
                color: Colors.textOnSurface
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
            }
        }
    }
}
