import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"

Rectangle {
    id: root

    signal clicked()

    implicitWidth: content.implicitWidth + 28
    implicitHeight: 28
    radius: 9
    color: Colors.surface
    border.color: Colors.secondary
    border.width: 1
    SystemClock { id: clock; precision: SystemClock.Seconds }
    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Text {
            Layout.alignment: Qt.AlignBaseline
            text: "◷"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            color: Colors.textOnSurface
        }

        Text {
            Layout.alignment: Qt.AlignBaseline
            text: Qt.formatDateTime(clock.date, "ddd dd/MM  HH:mm:ss")
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            color: Colors.textOnSurface
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
