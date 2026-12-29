import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"

GlassSurface {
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

    implicitHeight: 32
    height: 32
    radius: height / 2

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 5
        spacing: 6

        // Glass back button (<)
        Rectangle {
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24
            radius: height / 2
            color: backMa.containsMouse ? Colors.menuSurfaceHoverBg : Colors.menuPillBg
            border.color: backMa.containsMouse ? Colors.menuInnerActiveBorder : Colors.menuInnerBorder
            border.width: 1
            scale: backMa.pressed ? 0.92 : 1.0
            Behavior on color { ColorAnimation { duration: 120 } }
            Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -0.5
                text: "<"
                color: backMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                font.family: Vars.fontFamily
                font.pixelSize: 11
                font.weight: Vars.fontBoldWeight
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
            font.family: Vars.iconFontFamily
            font.pixelSize: 12
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: header.title
            color: Colors.menuTextPrimary
            font.family: Vars.fontFamily
            font.pixelSize: 11
            font.weight: Vars.fontBoldWeight
            elide: Text.ElideRight
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
        }

        // Optional Refresh glass button
        Rectangle {
            visible: header.showRefresh
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24
            radius: height / 2
            color: refreshMa.containsMouse ? Colors.menuSurfaceHoverBg : "transparent"
            border.color: refreshMa.containsMouse ? Colors.menuInnerBorder : "transparent"
            border.width: 1
            opacity: header.refreshing ? 0.5 : 1.0
            scale: refreshMa.pressed ? 0.92 : 1.0
            Behavior on color { ColorAnimation { duration: 120 } }
            Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

            Text {
                anchors.centerIn: parent
                text: Icons.refresh
                color: refreshMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                font.family: Vars.iconFontFamily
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

        // macOS Liquid Glass capsule toggle switch
        Rectangle {
            visible: header.showToggle
            Layout.preferredWidth: 34
            Layout.preferredHeight: 19
            radius: height / 2
            color: header.toggleActive ? header.accentColor : Qt.rgba(1, 1, 1, 0.16)
            border.color: header.toggleActive ? Qt.rgba(1, 1, 1, 0.28) : Colors.menuInnerBorder
            border.width: 1
            opacity: header.toggleBusy ? 0.55 : 1.0

            Behavior on color { ColorAnimation { duration: 150 } }
            Behavior on border.color { ColorAnimation { duration: 150 } }

            Rectangle {
                width: 15
                height: 15
                radius: 7.5
                y: 2
                x: header.toggleActive ? (parent.width - width - 2) : 2
                color: "#F8F8FA"
                border.color: Qt.rgba(1, 1, 1, 0.65)
                border.width: 1
                Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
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
