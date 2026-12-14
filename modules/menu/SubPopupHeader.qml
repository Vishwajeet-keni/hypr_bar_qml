import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"

Rectangle {
    id: header

    property string title: ""
    property string icon: ""
    property bool showToggle: false
    property bool toggleActive: false
    property bool toggleBusy: false
    property bool showRefresh: false
    property bool refreshing: false
    property color accentColor: Colors.macBlue

    signal backClicked()
    signal toggleClicked()
    signal refreshClicked()

    implicitHeight: 30
    height: 30
    radius: height / 2
    color: Colors.menuSurfaceBg
    border.color: Colors.menuInnerBorder
    border.width: 1

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 5
        spacing: 5

        // Back button (<)
        Rectangle {
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            radius: height / 2
            color: backMa.containsMouse ? Colors.menuSurfaceHoverBg : Qt.rgba(1, 1, 1, 0.06)

            Text {
                anchors.centerIn: parent
                text: "<"
                color: backMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 11
                font.bold: true
            }

            MouseArea {
                id: backMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: header.backClicked()
            }
        }

        // Icon + Title
        Text {
            visible: header.icon !== ""
            text: header.icon
            color: header.showToggle && header.toggleActive ? header.accentColor : Colors.menuTextPrimary
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 12
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: header.title
            color: Colors.menuTextPrimary
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 11
            font.bold: true
            elide: Text.ElideRight
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
        }

        // Optional Refresh button
        Rectangle {
            visible: header.showRefresh
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            radius: height / 2
            color: refreshMa.containsMouse ? Colors.menuSurfaceHoverBg : "transparent"
            opacity: header.refreshing ? 0.5 : 1.0

            Text {
                anchors.centerIn: parent
                text: Icons.refresh
                color: refreshMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 11
            }

            MouseArea {
                id: refreshMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (!header.refreshing) header.refreshClicked()
            }
        }

        // macOS-style pill toggle switch
        Rectangle {
            visible: header.showToggle
            Layout.preferredWidth: 32
            Layout.preferredHeight: 18
            radius: height / 2
            color: header.toggleActive ? header.accentColor : Qt.rgba(1, 1, 1, 0.16)
            opacity: header.toggleBusy ? 0.55 : 1.0

            Behavior on color { ColorAnimation { duration: 150 } }

            Rectangle {
                width: 14
                height: 14
                radius: 7
                y: 2
                x: header.toggleActive ? (parent.width - width - 2) : 2
                color: "#ffffff"
                Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (!header.toggleBusy) header.toggleClicked()
            }
        }
    }
}
