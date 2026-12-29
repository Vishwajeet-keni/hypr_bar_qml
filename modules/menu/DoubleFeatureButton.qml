import QtQuick
import QtQuick.Layouts

import "../../config"

GlassSurface {
    id: row

    property string icon: ""
    property string label: ""
    property bool busy: false
    property color accentColor: Colors.macBlue
    property int rowHeight: 30

    signal toggled()
    signal expanded()

    implicitHeight: rowHeight
    height: rowHeight
    radius: height / 2
    hovered: toggleMa.containsMouse || expandMa.containsMouse
    baseColor: toggleMa.containsMouse
        ? Colors.menuSurfaceHoverBg
        : (row.active ? Colors.menuSurfaceActiveBg : Colors.menuSurfaceBg)
    rimColor: (toggleMa.containsMouse || expandMa.containsMouse || row.active)
        ? Colors.menuInnerActiveBorder
        : Colors.menuInnerBorder
    sheenOpacity: row.active ? 1.0 : 0.85
    opacity: busy ? 0.6 : 1.0

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        spacing: 6

        // Left toggle area: glossy circular icon badge + label
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            RowLayout {
                anchors.fill: parent
                spacing: 7

                Rectangle {
                    Layout.preferredWidth: 22
                    Layout.preferredHeight: 22
                    Layout.alignment: Qt.AlignVCenter
                    radius: width / 2
                    color: row.active ? row.accentColor : Colors.menuPillBg
                    border.color: row.active ? Qt.rgba(1, 1, 1, 0.34) : Colors.menuInnerBorder
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 160 } }
                    Behavior on border.color { ColorAnimation { duration: 160 } }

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
                        color: row.active ? "#ffffff" : Colors.menuTextMuted
                        font.family: Vars.iconFontFamily
                        font.pixelSize: 11
                    }
                }

                Text {
                    text: row.label
                    color: row.active ? Colors.menuTextPrimary : Colors.menuTextMuted
                    font.family: Vars.fontFamily
                    font.pixelSize: 11
                    font.weight: row.active ? Vars.fontBoldWeight : Vars.fontWeight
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

        // Right expansion glass pill (>)
        Rectangle {
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            Layout.alignment: Qt.AlignVCenter
            radius: width / 2
            color: expandMa.containsMouse ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(1, 1, 1, 0.07)
            border.color: expandMa.containsMouse ? Colors.menuInnerActiveBorder : "transparent"
            border.width: 1
            scale: expandMa.pressed ? 0.92 : 1.0
            Behavior on color { ColorAnimation { duration: 110 } }
            Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 0.5
                text: ">"
                color: expandMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                font.family: Vars.fontFamily
                font.pixelSize: 11
                font.weight: Vars.fontBoldWeight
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
