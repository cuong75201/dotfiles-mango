import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "components"

PanelWindow {
    id: bar
    property var notificationServer
    anchors { top: true; left: true; right: true }
    implicitHeight: 52
    color: "transparent"
    exclusiveZone: 40
    WlrLayershell.layer: WlrLayer.Overlay

    function toggleVisibility() {
        if (visible) {
            calendar.visible = false
            archMenu.visible = false
            audioPopup.visible = false
            brightnessPopup.visible = false
            hardwarePopup.visible = false
            mediaPopup.visible = false
            wallpaperPopup.visible = false
        }

        visible = !visible
    }

    function openSettings() {
        archMenu.visible = true
    }

    IpcHandler {
        target: "statusbar"

        function toggle(): void {
            bar.toggleVisibility()
        }
    }

    Rectangle {
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: bar.exclusiveZone
        radius: 0
        color: Colors.surface

        RowLayout {
            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
                leftMargin: 8
            }
            spacing: 8

            Rectangle {
                id: archButton
                Layout.preferredWidth: 28; Layout.preferredHeight: 28
                radius: 9; color: Colors.primary
                Text {
                    anchors.centerIn: parent
                    text: ""
                    color: Colors.background
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 16
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        calendar.visible = false
                        audioPopup.visible = false
                        brightnessPopup.visible = false
                        hardwarePopup.visible = false
                        mediaPopup.visible = false
                        archMenu.visible = !archMenu.visible
                    }
                }
            }
            Workspaces {}
            ActiveWindow {}
        }

        RowLayout {
            anchors.centerIn: parent
            spacing: mediaPlayer.hasPlayer ? 8 : 0

            Behavior on spacing {
                NumberAnimation {
                    duration: 420
                    easing.type: Easing.OutCubic
                }
            }

            Clock {
                id: clock
                onClicked: {
                    mediaPopup.visible = false
                    calendar.visible = !calendar.visible
                }
            }

            MediaPlayer {
                id: mediaPlayer
                onClicked: {
                    calendar.visible = false
                    archMenu.visible = false
                    audioPopup.visible = false
                    brightnessPopup.visible = false
                    hardwarePopup.visible = false
                    mediaPopup.toggle()
                }
            }
        }

        RowLayout {
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
                rightMargin: 8
            }
            spacing: 8

            Wallpaper {
                onClicked: wallpaperPopup.toggle()
            }
            Battery {}
            Memory {
                id: memory
                onClicked: {
                    audioPopup.visible = false
                    brightnessPopup.visible = false
                    mediaPopup.visible = false
                    hardwarePopup.visible = !hardwarePopup.visible
                }
            }
            Brightness {
                id: brightness
                onClicked: {
                    audioPopup.visible = false
                    hardwarePopup.visible = false
                    mediaPopup.visible = false
                    brightnessPopup.toggle()
                }
            }
            Audio {
                id: audio
                onClicked: {
                    brightnessPopup.visible = false
                    hardwarePopup.visible = false
                    mediaPopup.visible = false
                    audioPopup.toggle()
                }
            }
            Tray { hostWindow: bar }
        }
    }

    CalendarPopup {
        id: calendar
        anchor.window: bar
        anchor.rect.x: Math.round((bar.width - width) / 2)
        anchor.rect.y: bar.exclusiveZone + 6
    }

    ArchMenuPopup {
        id: archMenu
        notificationServer: bar.notificationServer
        anchor.window: bar
        anchor.rect.x: 8
        anchor.rect.y: bar.exclusiveZone + 6
    }

    ValueSliderPopup {
        id: audioPopup
        kind: "audio"
        control: audio
        anchor.window: bar
        anchor.rect.x: bar.width - width - 8
        anchor.rect.y: bar.exclusiveZone + 6
    }

    HardwarePopup {
        id: hardwarePopup
        anchor.window: bar
        anchor.rect.x: bar.width - width - 8
        anchor.rect.y: bar.exclusiveZone + 6
    }

    ValueSliderPopup {
        id: brightnessPopup
        kind: "brightness"
        control: brightness
        anchor.window: bar
        anchor.rect.x: bar.width - width - 8
        anchor.rect.y: bar.exclusiveZone + 6
    }

    MediaPlayerPopup {
        id: mediaPopup
        player: mediaPlayer.player
        anchor.window: bar
        anchor.rect.x: Math.round((bar.width - width) / 2)
        anchor.rect.y: bar.exclusiveZone + 6
    }

    WallpaperPopup {
        id: wallpaperPopup
        anchor.window: bar
        anchor.rect.x: Math.round((bar.width - width) / 2)
        anchor.rect.y: bar.exclusiveZone + 6
    }

    Shape {
        anchors { left: parent.left; top: parent.top; topMargin: bar.exclusiveZone }
        width: 12
        height: 12

        ShapePath {
            fillColor: Colors.surface
            strokeWidth: 0
            PathSvg { path: "M 0 0 L 12 0 A 12 12 0 0 0 0 12 Z" }
        }
    }

    Shape {
        anchors { right: parent.right; top: parent.top; topMargin: bar.exclusiveZone }
        width: 12
        height: 12

        ShapePath {
            fillColor: Colors.surface
            strokeWidth: 0
            PathSvg { path: "M 0 0 L 12 0 L 12 12 A 12 12 0 0 0 0 0 Z" }
        }
    }
}
