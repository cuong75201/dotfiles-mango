import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../../theme"

Rectangle {
    id: root

    property string title: "Desktop"

    Layout.preferredWidth: Math.min(titleText.implicitWidth + 22, 280)
    Layout.preferredHeight: 28
    Layout.minimumWidth: 80
    radius: 9
    color: Colors.surface
    border.width: 1
    border.color: Colors.secondary

    Text {
        id: titleText
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: 11
            rightMargin: 11
        }
        text: root.title
        color: Colors.textOnSurface
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 11
        elide: Text.ElideRight
        maximumLineCount: 1
    }

    Process {
        running: true
        command: ["mmsg", "watch", "focusing-client"]

        stdout: SplitParser {
            onRead: data => {
                try {
                    const client = JSON.parse(data)
                    root.title = client.title || client.appid || "Desktop"
                } catch (error) {
                    console.warn("Could not parse focused window:", error)
                }
            }
        }
    }
}
