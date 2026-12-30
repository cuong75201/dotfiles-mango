import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../theme"

PopupWindow {
    id: root

    implicitWidth: 390
    implicitHeight: 430
    color: "transparent"
    // Allow the IPC shortcut to open the popup before the first bar click.
    // A focus grab would require a Wayland input serial from that click.
    grabFocus: false

    property string userName: Quickshell.env("USER") || "user"
    property string hostName: "archlinux"
    property string uptimeText: ""
    property string kernelVersion: "Linux"
    property var notificationServer
    readonly property var notifications: notificationServer
        ? notificationServer.trackedNotifications.values : []
    readonly property int notificationCount: notifications.length

    function run(command) {
        visible = false
        Quickshell.execDetached(command)
    }

    function toggle() {
        visible = !visible
    }

    function runAction(action) {
        if (action === "lock") run(["gtklock", "-d"])
        else if (action === "sleep") run(["systemctl", "suspend"])
        else if (action === "restart") run(["systemctl", "reboot"])
        else if (action === "shutdown") run(["systemctl", "poweroff"])
    }

    function refresh() {
        if (!infoProcess.running)
            infoProcess.running = true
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

    IpcHandler {
        target: "settings"

        function toggle(): void {
            root.toggle()
        }
    }

    Process {
        id: infoProcess
        command: ["sh", "-c", "printf 'host|'; hostname; printf 'uptime|'; uptime -p | sed 's/^up //'; printf 'kernel|'; uname -r"]
        stdout: SplitParser {
            onRead: data => {
                const separator = data.indexOf("|")
                if (separator < 0) return
                const key = data.slice(0, separator)
                const value = data.slice(separator + 1).trim()
                if (key === "host") root.hostName = value
                else if (key === "uptime") root.uptimeText = value
                else if (key === "kernel") root.kernelVersion = value
            }
        }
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
            anchors {
                fill: parent
                margins: 16
            }
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 40
                    radius: 20
                    color: Colors.primary

                    Text {
                        anchors.centerIn: parent
                        text: ""
                        color: Colors.background
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 20
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: root.userName + "@" + root.hostName
                        color: Colors.textOnSurface
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        font.bold: true
                    }

                    Text {
                        text: "Uptime: " + root.uptimeText
                        color: Colors.secondary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 9
                    }
                }

            }

            GridLayout {
                Layout.fillWidth: true
                columns: 4
                columnSpacing: 7

                Repeater {
                    model: [
                        { icon: "󰌾", label: "Lock", action: "lock", danger: false },
                        { icon: "󰤄", label: "Sleep", action: "sleep", danger: false },
                        { icon: "󰜉", label: "Restart", action: "restart", danger: false },
                        { icon: "󰐥", label: "Shutdown", action: "shutdown", danger: true }
                    ]

                    Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 58
                        radius: 9
                        color: modelData.danger ? Colors.primary : Colors.background
                        border.color: modelData.danger ? Colors.primary : Colors.secondary
                        border.width: 1

                        Column {
                            anchors.centerIn: parent
                            spacing: 4
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.icon
                                color: modelData.danger ? Colors.background : Colors.primary
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 15
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.label
                                color: modelData.danger ? Colors.background : Colors.textOnSurface
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 9
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.runAction(modelData.action)
                        }
                    }
                }
            }

            Text {
                text: "NOTIFICATIONS"
                color: Colors.secondary
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 9
                font.bold: true
            }

            ListView {
                id: notificationList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 7
                model: root.notificationServer
                    ? root.notificationServer.trackedNotifications : null

                delegate: Rectangle {
                    id: notificationCard
                    required property var modelData
                    width: ListView.view.width
                    height: Math.max(66, notificationContent.implicitHeight + 20)
                    radius: 10
                    color: Colors.background
                    border.color: Colors.secondary
                    border.width: 1

                    RowLayout {
                        id: notificationContent
                        anchors { fill: parent; margins: 10 }
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 34
                            Layout.preferredHeight: 34
                            radius: 10
                            color: Colors.primary

                            Text {
                                anchors.centerIn: parent
                                text: "󰂚"
                                color: Colors.background
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 16
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: notificationCard.modelData.appName || "Notification"
                                color: Colors.secondary
                                font.pixelSize: 9
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                text: notificationCard.modelData.summary
                                color: Colors.textOnSurface
                                font.pixelSize: 11
                                font.bold: true
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: notificationCard.modelData.body
                                textFormat: Text.PlainText
                                color: Colors.secondary
                                font.pixelSize: 9
                                elide: Text.ElideRight
                                maximumLineCount: 2
                                wrapMode: Text.Wrap
                            }
                        }

                        Text {
                            text: "×"
                            color: Colors.secondary
                            font.pixelSize: 15
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -6
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    notificationCard.modelData.dismiss()
                                    root.keepOpen()
                                }
                            }
                        }
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                visible: root.notificationCount === 0
                text: "󰂚  No notifications"
                color: Colors.secondary
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 10
            }

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "  Linux " + root.kernelVersion
                    color: Colors.secondary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "Clear all"
                    color: Colors.primary
                    font.pixelSize: 9
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const items = root.notifications.slice()
                            for (const notification of items)
                                notification.dismiss()
                            root.keepOpen()
                        }
                    }
                }
            }
        }
    }
}
