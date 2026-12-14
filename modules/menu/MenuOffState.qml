import QtQuick
import QtQuick.Layouts

import "../../config"

ColumnLayout {
    id: root

    property string icon: ""
    property string message: ""
    property string buttonLabel: "Turn On"

    signal actionClicked()

    spacing: 8

    Text {
        text: root.icon
        color: Colors.menuTextMuted
        font.family: "JetBrains Mono Nerd Font"
        font.pixelSize: 22
        Layout.alignment: Qt.AlignHCenter
    }

    Text {
        text: root.message
        color: Colors.menuTextMuted
        font.family: "JetBrains Mono Nerd Font"
        font.pixelSize: 11
        Layout.alignment: Qt.AlignHCenter
    }

    Rectangle {
        Layout.preferredWidth: 82
        Layout.preferredHeight: 26
        Layout.alignment: Qt.AlignHCenter
        radius: height / 2
        color: btnMa.containsMouse ? Colors.macBlueHover : Colors.macBlue

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            color: "#ffffff"
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 11
            font.bold: true
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.actionClicked()
        }
    }
}
