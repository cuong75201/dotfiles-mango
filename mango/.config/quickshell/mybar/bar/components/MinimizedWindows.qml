import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "../../theme"

PanelWindow {
    id: root

    property var minimizedClients: []
    property int selectedIndex: 0
    property var targetScreen: Quickshell.screens[0]
    property string targetMonitor: ""
    property int targetTag: 0
    property bool pendingOpen: false

    screen: targetScreen
    anchors.top: true
    margins.top: 82
    implicitWidth: Math.min(460, targetScreen ? targetScreen.width - 24 : 460)
    implicitHeight: Math.min(410, 126 + Math.max(1, minimizedClients.length) * 54)
    color: "transparent"
    exclusiveZone: 0
    visible: false
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function updateClients(data) {
        try {
            const clients = JSON.parse(data).clients ?? []
            const selectedId = visible ? minimizedClients[selectedIndex]?.id : undefined
            minimizedClients = clients.filter(client => client.is_minimized && !client.is_namedscratchpad)
            const newIndex = minimizedClients.findIndex(client => client.id === selectedId)
            selectedIndex = newIndex >= 0 ? newIndex : 0
        } catch (error) {
            console.warn("Could not parse minimized windows:", error)
        }
    }

    function iconFor(appId) {
        const entry = appId ? DesktopEntries.heuristicLookup(appId) : null
        return Quickshell.iconPath(entry?.icon || appId?.toLowerCase() || "application-x-executable",
                                   "application-x-executable")
    }

    function displayTitle(client) {
        const title = client.title || client.appid || "Untitled"
        const matchingTitles = minimizedClients.filter(other =>
            other.title === client.title && other.appid === client.appid)
        return matchingTitles.length > 1 ? title + " · #" + client.id : title
    }

    function toggle() {
        if (visible) {
            visible = false
        } else if (!pendingOpen) {
            pendingOpen = true
            monitorProcess.running = true
        }
    }

    function activate(restore) {
        const client = minimizedClients[selectedIndex]
        if (!client) return
        visible = false
        Quickshell.execDetached(["sh", Quickshell.env("HOME") + "/.config/quickshell/mybar/scripts/open-minimized.sh",
                                 String(client.id), restore ? "restore" : "float"])
    }

    function closeSelected() {
        const client = minimizedClients[selectedIndex]
        if (!client) return
        Quickshell.execDetached(["sh", Quickshell.env("HOME") + "/.config/quickshell/mybar/scripts/open-minimized.sh",
                                 String(client.id), "close"])
    }

    onVisibleChanged: {
        if (visible) {
            selectedIndex = 0
            Qt.callLater(() => {
                windowList.positionViewAtBeginning()
                keyArea.forceActiveFocus()
            })
        }
    }

    IpcHandler {
        target: "minimized"
        function toggle(): void { root.toggle() }
    }

    Process {
        id: monitorProcess
        command: ["mmsg", "get", "all-monitors"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const monitors = JSON.parse(this.text).monitors ?? []
                    const active = monitors.find(monitor => monitor.active)
                    root.targetMonitor = active?.name ?? ""
                    root.targetTag = active?.tags?.find(tag => tag.is_active)?.index ?? 0
                    root.targetScreen = Quickshell.screens.find(screen => screen.name === root.targetMonitor)
                                        ?? Quickshell.screens[0]
                } catch (error) {
                    console.warn("Could not find focused monitor:", error)
                }
                root.pendingOpen = false
                root.visible = true
            }
        }
    }

    Process {
        running: true
        command: ["mmsg", "watch", "all-clients"]
        stdout: SplitParser { onRead: data => root.updateClients(data) }
    }

    Item {
        id: keyArea
        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                if (root.minimizedClients.length)
                    root.selectedIndex = (root.selectedIndex + (event.key === Qt.Key_Backtab ? -1 : 1)
                                          + root.minimizedClients.length) % root.minimizedClients.length
                event.accepted = true
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                root.activate(!!(event.modifiers & Qt.ControlModifier))
                event.accepted = true
            } else if (event.key === Qt.Key_Delete) {
                root.closeSelected()
                event.accepted = true
            } else if (event.key === Qt.Key_Escape) {
                root.visible = false
                event.accepted = true
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 14
            color: Colors.surface
            border.color: Colors.secondary
            border.width: 1

            ColumnLayout {
                anchors { fill: parent; margins: 16 }
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Minimized windows"
                        color: Colors.textOnSurface
                        font.pixelSize: 16
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: String(root.minimizedClients.length)
                        color: Colors.primary
                        font.pixelSize: 13
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: root.targetTag ? "Workspace " + root.targetTag + " · " + root.targetMonitor
                                         : "Current workspace"
                    color: Colors.secondary
                    font.pixelSize: 11
                }

                ListView {
                    id: windowList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 4
                    model: root.minimizedClients
                    currentIndex: root.selectedIndex

                    delegate: Rectangle {
                        id: windowRow
                        required property var modelData
                        required property int index
                        width: ListView.view.width
                        height: 50
                        radius: 9
                        color: index === root.selectedIndex ? Colors.primary : Colors.background

                        RowLayout {
                            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                            spacing: 10

                            IconImage {
                                Layout.preferredWidth: 28
                                Layout.preferredHeight: 28
                                implicitSize: 28
                                source: root.iconFor(windowRow.modelData.appid)
                                asynchronous: true
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    Layout.fillWidth: true
                                    text: root.displayTitle(windowRow.modelData)
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: windowRow.index === root.selectedIndex ? Colors.background : Colors.textOnSurface
                                    font.pixelSize: 12
                                    font.bold: windowRow.index === root.selectedIndex
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: "Window #" + windowRow.modelData.id + " · "
                                          + (windowRow.modelData.appid || "Application") + " · "
                                          + (windowRow.modelData.monitor || "")
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: windowRow.index === root.selectedIndex ? Colors.background : Colors.secondary
                                    font.pixelSize: 10
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectedIndex = index
                            onDoubleClicked: root.activate(false)
                        }
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    visible: root.minimizedClients.length === 0
                    text: "No minimized windows"
                    color: Colors.secondary
                    font.pixelSize: 12
                }

                Text {
                    Layout.fillWidth: true
                    text: "Tab Select  |  Enter Float  |  Ctrl+Enter Restore  |  Del Close  |  Esc Exit"
                    color: Colors.secondary
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }
        }
    }
}
