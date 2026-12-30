import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import "../../theme"

PopupWindow {
    id: root

    property string wallpaperDirectory: Quickshell.env("HOME") + "/wallpapers"
    property string selectedPath: ""

    implicitWidth: 650
    implicitHeight: 430
    color: "transparent"
    // IPC can open this before the bar has received any pointer event. A
    // focused Wayland popup needs an input serial, so do not request a grab.
    grabFocus: false

    function toggle() {
        visible = !visible
    }

    function keepOpen() {
        closeTimer.restart()
    }

    function localPath(fileUrl) {
        return decodeURIComponent(String(fileUrl).replace(/^file:\/\//, ""))
    }

    function setWallpaper(fileUrl) {
        const path = localPath(fileUrl)
        selectedPath = path
        lastWallpaperFile.setText(path + "\n")
        Quickshell.execDetached([
            "awww", "img", path,
            "--transition-type", "grow",
            "--transition-duration", "1.2",
            "--transition-fps", "60"
        ])
        matugenProcess.exec([
            "matugen", "image", path,
            "--source-color-index", "0",
            "--type", "scheme-tonal-spot",
            "--contrast", "-0.5",
            "--quiet"
        ])
        visible = false
    }

    onVisibleChanged: {
        if (visible)
            closeTimer.restart()
        else
            closeTimer.stop()
    }

    IpcHandler {
        target: "wallpaper"

        function toggle(): void {
            root.toggle()
        }
    }

    Timer {
        id: closeTimer
        interval: 5000
        onTriggered: root.visible = false
    }

    Process {
        id: matugenProcess
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0)
                Quickshell.reload(false)
        }
    }

    FileView {
        id: lastWallpaperFile
        path: Quickshell.env("HOME")
            + "/.config/quickshell/mybar/.last-wallpaper"
        atomicWrites: true
        printErrors: true
    }


    FolderListModel {
        id: wallpapers
        folder: "file://" + root.wallpaperDirectory
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.gif"]
        showDirs: false
        showDotAndDotDot: false
        sortField: FolderListModel.Name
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
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 9

                Text {
                    text: "󰸉"
                    color: Colors.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 16
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        text: "WALLPAPER"
                        color: Colors.textOnSurface
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        font.bold: true
                    }
                    Text {
                        text: root.wallpaperDirectory
                        color: Colors.secondary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 8
                    }
                }

                Rectangle {
                    implicitWidth: shortcutText.implicitWidth + 16
                    implicitHeight: 22
                    radius: 7
                    color: Colors.background
                    border.color: Colors.secondary
                    Text {
                        id: shortcutText
                        anchors.centerIn: parent
                        text: "SUPER + W"
                        color: Colors.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 9
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Colors.secondary }

            GridView {
                id: grid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: 154
                cellHeight: 112
                model: wallpapers

                delegate: Item {
                    required property string fileName
                    required property url fileUrl
                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        anchors { fill: parent; margins: 5 }
                        radius: 10
                        color: Colors.background
                        border.color: cardMouse.containsMouse ? Colors.primary : Colors.secondary
                        border.width: cardMouse.containsMouse ? 2 : 1
                        clip: true
                        scale: cardMouse.containsMouse ? 1.03 : 1

                        Behavior on scale {
                            NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
                        }

                        Image {
                            anchors.fill: parent
                            source: fileUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                        }

                        Rectangle {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                            height: 25
                            color: Colors.surface
                            opacity: 0.9
                            Text {
                                anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                                verticalAlignment: Text.AlignVCenter
                                text: fileName
                                elide: Text.ElideMiddle
                                color: Colors.textOnSurface
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 8
                            }
                        }

                        MouseArea {
                            id: cardMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.setWallpaper(fileUrl)
                        }
                    }
                }

                ScrollBar.vertical: ScrollBar {}
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                visible: wallpapers.count === 0
                text: "Không tìm thấy ảnh wallpaper"
                color: Colors.secondary
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 10
            }
        }
    }
}
