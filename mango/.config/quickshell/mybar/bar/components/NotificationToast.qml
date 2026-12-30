import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../theme"

PanelWindow {
    id: root

    property var notification
    property string appName: ""
    property string summary: ""
    property string body: ""
    property real slideOffset: 0
    signal activated()

    implicitWidth: 360
    implicitHeight: 108
    visible: false
    color: "transparent"
    exclusiveZone: 0
    focusable: false
    WlrLayershell.layer: WlrLayer.Overlay

    anchors {
        top: true
        right: true
    }

    margins {
        top: 48
        right: 8
    }

    function showNotification(value) {
        exitAnimation.stop()
        notification = value
        appName = value ? (value.appName || "Notification") : "Notification"
        summary = value ? value.summary : ""
        body = value ? value.body : ""
        visible = true
        closeTimer.restart()
        enterAnimation.restart()
    }

    function showTest() {
        exitAnimation.stop()
        notification = null
        appName = "MyBar Test"
        summary = "Toast thử nghiệm"
        body = "Nếu bạn thấy thông báo này thì toast đang hoạt động."
        visible = true
        closeTimer.restart()
        enterAnimation.restart()
    }

    IpcHandler {
        target: "toast"

        function test(): void {
            root.showTest()
        }
    }

    function hideToast() {
        enterAnimation.stop()
        closeTimer.stop()
        exitAnimation.restart()
    }

    Timer {
        id: closeTimer
        interval: 5000
        onTriggered: root.hideToast()
    }

    ParallelAnimation {
        id: enterAnimation
        NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "slideOffset"; from: 36; to: 0; duration: 240; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: exitAnimation
        NumberAnimation { target: card; property: "opacity"; to: 0; duration: 150; easing.type: Easing.InCubic }
        NumberAnimation { target: root; property: "slideOffset"; to: 28; duration: 180; easing.type: Easing.InCubic }
        onFinished: root.visible = false
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 14
        color: Colors.surface
        border.color: Colors.primary
        border.width: 1
        transform: Translate { x: root.slideOffset }

        HoverHandler {
            onHoveredChanged: {
                if (hovered)
                    closeTimer.stop()
                else if (root.visible)
                    closeTimer.restart()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.activated()
                root.hideToast()
            }
        }

        RowLayout {
            id: content
            anchors { fill: parent; margins: 14 }
            spacing: 11

            Rectangle {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                radius: 11
                color: Colors.primary

                Text {
                    anchors.centerIn: parent
                    text: "󰂚"
                    color: Colors.background
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 18
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: root.appName
                    color: Colors.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: root.summary
                    color: Colors.textOnSurface
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: root.body
                    color: Colors.secondary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                    maximumLineCount: 2
                    wrapMode: Text.Wrap
                    elide: Text.ElideRight
                }
            }

            Text {
                Layout.alignment: Qt.AlignTop
                text: "×"
                color: Colors.secondary
                font.pixelSize: 15

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.hideToast()
                }
            }
        }
    }
}
