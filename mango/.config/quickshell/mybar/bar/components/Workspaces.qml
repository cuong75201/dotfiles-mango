import QtQuick
import Quickshell.Io
import qs.theme

Row {
    id: root

    spacing: 6
    property var activeWorkspaceIds: []

    function updateWorkspaces(data) {
        try {
            const state = JSON.parse(data)
            const activeIds = []

            for (const monitor of state.all_tags ?? []) {
                for (const tag of monitor.tags ?? []) {
                    if (tag.is_active && !activeIds.includes(tag.index))
                        activeIds.push(tag.index)
                }
            }

            activeWorkspaceIds = activeIds
        } catch (error) {
            console.warn("Could not parse workspace state:", error)
        }
    }

    Process {
        running: true
        command: ["mmsg", "watch", "all-tags"]

        stdout: SplitParser {
            onRead: data => root.updateWorkspaces(data)
        }
    }

    Repeater {
        model: 9

        delegate: Rectangle {
            required property int index

            readonly property int workspaceId: index + 1
            readonly property bool active: root.activeWorkspaceIds.includes(workspaceId)

            width: 25
            height: 25
            radius: 10
            color: active ? Colors.primary : Colors.surface

            Text {
                anchors.centerIn: parent

                text: workspaceId
                color: parent.active ? Colors.background : Colors.primary

                font.pixelSize: 13
            }

            Process {
                id: switchProcess

                command: [
                    "mmsg",
                    "dispatch",
                    "view," + workspaceId + ",0"
                ]
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor

                onClicked: switchProcess.running = true
            }
        }
    }
}
