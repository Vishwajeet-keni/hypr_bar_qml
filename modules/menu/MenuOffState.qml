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

    GlassSurface {
        Layout.preferredWidth: 44
        Layout.preferredHeight: 44
        Layout.alignment: Qt.AlignHCenter
        radius: width / 2

        Text {
            anchors.centerIn: parent
            text: root.icon
            color: Colors.menuTextMuted
            font.family: Vars.iconFontFamily
            font.pixelSize: 20
        }
    }

    GlassSurface {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: offMsg.implicitWidth + 24
        Layout.preferredHeight: 28
        radius: height / 2

        Text {
            id: offMsg
            anchors.centerIn: parent
            text: root.message
            color: Colors.menuTextPrimary
            font.family: Vars.fontFamily
            font.pixelSize: 11
        }
    }

    Rectangle {
        Layout.preferredWidth: 88
        Layout.preferredHeight: 28
        Layout.alignment: Qt.AlignHCenter
        radius: height / 2
        color: btnMa.containsMouse ? Colors.macBlueHover : Colors.macBlue
        border.color: Qt.rgba(1, 1, 1, 0.30)
        border.width: 1
        scale: btnMa.pressed ? 0.95 : 1.0
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on scale { NumberAnimation { duration: 90 } }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: Math.max(1, parent.radius - 1)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.28) }
                GradientStop { position: 0.5; color: "transparent" }
            }
        }

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            color: "#ffffff"
            font.family: Vars.fontFamily
            font.pixelSize: 11
            font.weight: Vars.fontBoldWeight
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
