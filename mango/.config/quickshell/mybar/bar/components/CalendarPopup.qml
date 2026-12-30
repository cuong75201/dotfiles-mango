import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../theme"

PopupWindow {
    id: root

    implicitWidth: 330
    implicitHeight: 300
    color: "transparent"
    grabFocus: true

    property date today: new Date()
    property date shownMonth: new Date(today.getFullYear(), today.getMonth(), 1)
    property var calendarCells: buildCalendarCells()

    readonly property var monthNames: [
        "Tháng 1", "Tháng 2", "Tháng 3", "Tháng 4", "Tháng 5", "Tháng 6",
        "Tháng 7", "Tháng 8", "Tháng 9", "Tháng 10", "Tháng 11", "Tháng 12"
    ]
    readonly property var weekdayNames: ["T2", "T3", "T4", "T5", "T6", "T7", "CN"]

    function buildCalendarCells() {
        const first = new Date(shownMonth.getFullYear(), shownMonth.getMonth(), 1)
        const mondayOffset = (first.getDay() + 6) % 7
        const start = new Date(first.getFullYear(), first.getMonth(), 1 - mondayOffset)
        const cells = []

        for (let i = 0; i < 42; ++i) {
            const date = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i)
            cells.push({
                day: date.getDate(),
                month: date.getMonth(),
                year: date.getFullYear(),
                currentMonth: date.getMonth() === shownMonth.getMonth()
                    && date.getFullYear() === shownMonth.getFullYear()
            })
        }

        return cells
    }

    function changeMonth(offset) {
        shownMonth = new Date(shownMonth.getFullYear(), shownMonth.getMonth() + offset, 1)
        calendarCells = buildCalendarCells()
    }

    function isToday(cell) {
        return cell.day === today.getDate()
            && cell.month === today.getMonth()
            && cell.year === today.getFullYear()
    }

    function isoWeek(date) {
        const value = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()))
        value.setUTCDate(value.getUTCDate() + 4 - (value.getUTCDay() || 7))
        const yearStart = new Date(Date.UTC(value.getUTCFullYear(), 0, 1))
        return Math.ceil((((value - yearStart) / 86400000) + 1) / 7)
    }

    function keepOpen() {
        closeTimer.restart()
    }

    onVisibleChanged: {
        if (visible)
            closeTimer.restart()
        else
            closeTimer.stop()
    }

    Timer {
        id: closeTimer
        interval: 5000
        onTriggered: root.visible = false
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.today = new Date()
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

        ColumnLayout {
            anchors {
                fill: parent
                margins: 16
            }
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "▦  " + root.monthNames[root.shownMonth.getMonth()]
                        + ", " + root.shownMonth.getFullYear()
                    color: Colors.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    implicitWidth: weekLabel.implicitWidth + 16
                    implicitHeight: 22
                    radius: 6
                    color: Colors.secondary

                    Text {
                        id: weekLabel
                        anchors.centerIn: parent
                        text: "Tuần " + root.isoWeek(root.today)
                        color: Colors.background
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Colors.secondary
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: 0

                Repeater {
                    model: root.weekdayNames

                    Text {
                        required property string modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 20
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        color: modelData === "CN" ? Colors.primary : Colors.secondary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                        font.bold: modelData === "CN"
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 7
                columnSpacing: 0
                rowSpacing: 2

                Repeater {
                    model: root.calendarCells

                    Rectangle {
                        required property var modelData
                        readonly property bool todayCell: root.isToday(modelData)

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: todayCell ? Colors.primary : "transparent"
                        radius: Math.min(width, height) / 2

                        Text {
                            anchors.centerIn: parent
                            text: parent.modelData.day
                            color: parent.todayCell ? Colors.background
                                : parent.modelData.currentMonth ? Colors.textOnSurface
                                : Colors.secondary
                            opacity: parent.modelData.currentMonth || parent.todayCell ? 1 : 0.45
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                            font.bold: parent.todayCell
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Colors.secondary
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "‹  Tháng trước"
                    color: Colors.textOnSurface
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.changeMonth(-1)
                            root.keepOpen()
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "Tháng sau  ›"
                    color: Colors.textOnSurface
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.changeMonth(1)
                            root.keepOpen()
                        }
                    }
                }
            }
        }
    }
}
