import QtQuick
import QtQuick.Layouts
import "../../theme"

Rectangle {
    id: root
    property string icon: ""
    property string label: ""
    property string tone: "subtle"
    property bool selected: false
    property bool clickable: false
    signal clicked()
    implicitWidth: contentRow.implicitWidth + 22
    implicitHeight: 28
    radius: 9
    color: selected ? Colors.primary : Colors.surface
    border.width: 1
    border.color: selected ? Colors.primary : Colors.secondary

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: root.icon !== "" && root.label !== "" ? 6 : 0

        Text {
            Layout.alignment: Qt.AlignBaseline
            text: root.icon
            visible: root.icon !== ""
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            font.bold: root.selected
            color: root.selected ? Colors.background :
                   root.tone === "success" ? Colors.primary : Colors.textOnSurface
        }

        Text {
            id: labelText
            Layout.alignment: Qt.AlignBaseline
            text: root.label
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            font.bold: root.selected
            color: root.selected ? Colors.background :
                   root.tone === "success" ? Colors.primary : Colors.textOnSurface
        }
    }
    MouseArea {
        anchors.fill: parent
        enabled: root.clickable
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
