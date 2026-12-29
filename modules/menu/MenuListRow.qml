import QtQuick
import QtQuick.Layouts

import "../../config"

GlassSurface {
    id: row

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property string badgeIcon: ""
    property bool mutedIcon: false
    property bool showAction: false
    property string actionIcon: ""
    property bool actionBold: false
    property bool busy: false

    signal clicked()
    signal actionClicked()

    height: 38
    radius: 14
    hovered: rowMa.containsMouse

    MouseArea {
        id: rowMa
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (!row.busy) row.clicked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 7
        anchors.rightMargin: 7
        spacing: 8

        Rectangle {
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24
            radius: width / 2
            color: row.active ? Colors.macBlue : Colors.menuPillBg
            border.color: row.active ? Qt.rgba(1, 1, 1, 0.34) : Colors.menuInnerBorder
            border.width: 1

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: Math.max(1, parent.radius - 1)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, row.active ? 0.30 : 0.14) }
                    GradientStop { position: 0.55; color: "transparent" }
                }
            }

            Text {
                anchors.centerIn: parent
                text: row.icon
                color: row.active ? "#ffffff" : (row.mutedIcon ? Colors.menuTextMuted : Colors.menuTextPrimary)
                font.family: Vars.iconFontFamily
                font.pixelSize: 11
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            RowLayout {
                spacing: 4
                Text {
                    text: row.title
                    color: Colors.menuTextPrimary
                    font.family: Vars.fontFamily
                    font.pixelSize: 11
                    font.weight: row.active ? Vars.fontBoldWeight : Vars.fontWeight
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    visible: row.badgeIcon !== ""
                    text: row.badgeIcon
                    color: Colors.menuTextMuted
                    font.family: Vars.iconFontFamily
                    font.pixelSize: 9
                }
            }

            Text {
                text: row.subtitle
                color: row.active ? Colors.macGreen : Colors.menuTextMuted
                font.family: Vars.fontFamily
                font.pixelSize: 10
            }
        }

        Rectangle {
            visible: row.showAction
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            radius: height / 2
            color: actMa.containsMouse ? Qt.rgba(1.0, 0.271, 0.227, 0.24) : Qt.rgba(1, 1, 1, 0.07)
            border.color: actMa.containsMouse ? Qt.rgba(1.0, 0.271, 0.227, 0.52) : "transparent"
            border.width: 1
            scale: actMa.pressed ? 0.92 : 1.0
            Behavior on color { ColorAnimation { duration: 110 } }
            Behavior on scale { NumberAnimation { duration: 90 } }

            Text {
                anchors.centerIn: parent
                text: row.actionIcon
                color: actMa.containsMouse ? Colors.macRed : Colors.menuTextMuted
                font.family: Vars.iconFontFamily
                font.pixelSize: 10
                font.weight: row.actionBold ? Vars.fontBoldWeight : Vars.fontWeight
            }

            MouseArea {
                id: actMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (!row.busy) row.actionClicked()
            }
        }
    }
}
