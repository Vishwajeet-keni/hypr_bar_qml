import QtQuick
import QtQuick.Layouts

import "../../config"

Rectangle {
    id: row

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property string badgeIcon: ""
    property bool active: false
    property bool mutedIcon: false
    property bool showAction: false
    property string actionIcon: ""
    property bool actionBold: false
    property bool busy: false

    signal clicked()
    signal actionClicked()

    height: 36
    radius: 14
    color: active
        ? Colors.menuSurfaceActiveBg
        : (rowMa.containsMouse ? Colors.menuSurfaceHoverBg : Colors.menuSurfaceBg)
    border.color: (active || rowMa.containsMouse) ? Colors.menuInnerActiveBorder : Colors.menuInnerBorder
    border.width: 1

    Behavior on color { ColorAnimation { duration: 120 } }

    MouseArea {
        id: rowMa
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (!row.busy) row.clicked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        spacing: 7

        Rectangle {
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            radius: width / 2
            color: row.active ? Colors.macBlue : Qt.rgba(1, 1, 1, 0.10)
            border.color: row.active ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.08)
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: row.icon
                color: row.active ? "#ffffff" : (row.mutedIcon ? Colors.menuTextMuted : Colors.menuTextPrimary)
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 11
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            RowLayout {
                spacing: 4
                Text {
                    text: row.title
                    color: Colors.menuTextPrimary
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 11
                    font.bold: row.active
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    visible: row.badgeIcon !== ""
                    text: row.badgeIcon
                    color: Colors.menuTextMuted
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 9
                }
            }

            Text {
                text: row.subtitle
                color: row.active ? Colors.macGreen : Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 10
            }
        }

        Rectangle {
            visible: row.showAction
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            radius: height / 2
            color: actMa.containsMouse ? Qt.rgba(1.0, 0.271, 0.227, 0.22) : Qt.rgba(1, 1, 1, 0.05)

            Text {
                anchors.centerIn: parent
                text: row.actionIcon
                color: actMa.containsMouse ? Colors.macRed : Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 10
                font.bold: row.actionBold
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
