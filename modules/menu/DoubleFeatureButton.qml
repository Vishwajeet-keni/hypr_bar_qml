import QtQuick
import QtQuick.Layouts

import "../../config"

Rectangle {
    id: row

    property string icon: ""
    property string label: ""
    property bool active: false
    property bool busy: false
    property color accentColor: Colors.macBlue
    property int rowHeight: 30

    signal toggled()
    signal expanded()

    implicitHeight: rowHeight
    height: rowHeight
    radius: height / 2

    color: toggleMa.containsMouse
        ? Colors.menuSurfaceHoverBg
        : (active ? Colors.menuSurfaceActiveBg : Colors.menuSurfaceBg)
    border.color: (toggleMa.containsMouse || expandMa.containsMouse)
        ? Colors.menuInnerActiveBorder
        : Colors.menuInnerBorder
    border.width: 1
    opacity: busy ? 0.6 : 1.0

    Behavior on color { ColorAnimation { duration: 130 } }
    Behavior on border.color { ColorAnimation { duration: 130 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        spacing: 6

        // Left toggle area: circular macOS icon badge + label
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            RowLayout {
                anchors.fill: parent
                spacing: 7

                Rectangle {
                    Layout.preferredWidth: 21
                    Layout.preferredHeight: 21
                    Layout.alignment: Qt.AlignVCenter
                    radius: width / 2
                    color: row.active ? row.accentColor : Qt.rgba(1, 1, 1, 0.12)
                    border.color: row.active ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.10)
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 160 } }

                    Text {
                        anchors.centerIn: parent
                        text: row.icon
                        color: row.active ? "#ffffff" : Colors.menuTextMuted
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 11
                    }
                }

                Text {
                    text: row.label
                    color: row.active ? Colors.menuTextPrimary : Colors.menuTextMuted
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 11
                    font.bold: row.active
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                }
            }

            MouseArea {
                id: toggleMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (!row.busy) row.toggled()
            }
        }

        // Right expansion pill (>)
        Rectangle {
            Layout.preferredWidth: 21
            Layout.preferredHeight: 21
            Layout.alignment: Qt.AlignVCenter
            radius: width / 2
            color: expandMa.containsMouse ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.06)
            border.color: expandMa.containsMouse ? Colors.menuInnerActiveBorder : "transparent"
            border.width: 1
            Behavior on color { ColorAnimation { duration: 110 } }

            Text {
                anchors.centerIn: parent
                text: ">"
                color: expandMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 11
                font.bold: true
            }

            MouseArea {
                id: expandMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: row.expanded()
            }
        }
    }
}
