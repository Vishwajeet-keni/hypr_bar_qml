import QtQuick

import "../../assets"
import "../../config"

Rectangle {
    id: pill

    property alias text: input.text
    property bool password: false
    property bool showPassword: false
    property bool enabled: true
    readonly property bool inputFocused: input.activeFocus

    signal submitted()
    signal escaped()

    function focusInput() {
        input.forceActiveFocus()
    }

    implicitHeight: 28
    height: 28
    radius: height / 2
    color: Qt.rgba(0, 0, 0, 0.24)
    border.color: input.activeFocus ? Colors.macBlue : Colors.menuInnerBorder
    border.width: 1
    opacity: enabled ? 1.0 : 0.6

    Behavior on border.color { ColorAnimation { duration: 130 } }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: pill.password ? 26 : 10
        verticalAlignment: TextInput.AlignVCenter
        enabled: pill.enabled
        color: Colors.menuTextPrimary
        font.family: Vars.fontFamily
        font.pixelSize: 11
        echoMode: (!pill.password || pill.showPassword) ? TextInput.Normal : TextInput.Password
        clip: true
        Keys.onEscapePressed: pill.escaped()
        Keys.onReturnPressed: pill.submitted()
    }

    Text {
        visible: pill.password
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: pill.showPassword ? Icons.eye : Icons.eyeOff
        color: Colors.menuTextMuted
        font.family: Vars.iconFontFamily
        font.pixelSize: 11

        MouseArea {
            anchors.fill: parent
            anchors.margins: -3
            cursorShape: Qt.PointingHandCursor
            onClicked: pill.showPassword = !pill.showPassword
        }
    }
}
