import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../../theme"

RowLayout {
    id: root

    property var hostWindow
    spacing: 6

    Repeater {
        model: SystemTray.items

        delegate: Rectangle {
            id: trayButton

            required property var modelData

            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            radius: 9
            color: mouseArea.containsMouse ? Colors.secondary : Colors.surface

            IconImage {
                anchors.centerIn: parent
                width: 18
                height: 18
                implicitSize: 18
                source: trayButton.modelData.icon
                asynchronous: true
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor

                onClicked: mouse => {
                    if (trayButton.modelData.hasMenu
                            && (mouse.button === Qt.RightButton || trayButton.modelData.onlyMenu)) {
                        const point = trayButton.mapToItem(null, 0, trayButton.height)
                        trayButton.modelData.display(root.hostWindow, point.x, point.y)
                    } else if (mouse.button === Qt.MiddleButton) {
                        trayButton.modelData.secondaryActivate()
                    } else {
                        trayButton.modelData.activate()
                    }
                }

                onWheel: wheel =>
                    trayButton.modelData.scroll(wheel.angleDelta.y, false)
            }
        }
    }
}
