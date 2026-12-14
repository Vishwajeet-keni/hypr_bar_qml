import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"

Item {
    id: root

    // Data-driven power options so Suspend / Hibernate can be added cleanly later.
    // All actions remain unlinked for now as requested.
    readonly property var powerOptions: [
        { id: "shutdown", label: "Shutdown", icon: Icons.power,  danger: true  },
        { id: "reboot",   label: "Reboot",   icon: Icons.reboot, danger: false },
        { id: "logout",   label: "Logout",   icon: Icons.logout, danger: false }
        // Future options:
        // { id: "suspend",   label: "Suspend",   icon: Icons.suspend,   danger: false },
        // { id: "hibernate", label: "Hibernate", icon: Icons.hibernate, danger: false }
    ]

    implicitWidth: 170
    implicitHeight: Math.ceil(mainCol.implicitHeight)

    ColumnLayout {
        id: mainCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 6

        SubPopupHeader {
            Layout.fillWidth: true
            title: "Power"
            icon: Icons.power
            onBackClicked: AppState.openMenu("main")
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5

            Repeater {
                model: root.powerOptions

                delegate: Rectangle {
                    id: optPill
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    radius: height / 2
                    color: (optMa.containsMouse && modelData.danger)
                        ? Qt.rgba(1.0, 0.271, 0.227, 0.20)
                        : (optMa.containsMouse ? Colors.menuSurfaceHoverBg : Colors.menuSurfaceBg)
                    border.color: (optMa.containsMouse && modelData.danger)
                        ? Qt.rgba(1.0, 0.271, 0.227, 0.55)
                        : (optMa.containsMouse ? Colors.menuInnerActiveBorder : Colors.menuInnerBorder)
                    border.width: 1
                    scale: optMa.pressed ? 0.97 : 1.0

                    Behavior on color { ColorAnimation { duration: 120 } }
                    Behavior on border.color { ColorAnimation { duration: 120 } }
                    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 5
                        anchors.rightMargin: 10
                        spacing: 8

                        Rectangle {
                            Layout.preferredWidth: 22
                            Layout.preferredHeight: 22
                            radius: width / 2
                            color: optPill.modelData.danger
                                ? Qt.rgba(1.0, 0.271, 0.227, 0.20)
                                : Qt.rgba(1, 1, 1, 0.10)

                            Text {
                                anchors.centerIn: parent
                                text: optPill.modelData.icon
                                color: optPill.modelData.danger ? Colors.macRed : Colors.menuTextPrimary
                                font.family: "JetBrains Mono Nerd Font"
                                font.pixelSize: 11
                            }
                        }

                        Text {
                            text: optPill.modelData.label
                            color: (optMa.containsMouse && optPill.modelData.danger) ? Colors.macRed : Colors.menuTextPrimary
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: 11
                            font.bold: true
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        id: optMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            // Unlinked for now as requested
                        }
                    }
                }
            }
        }
    }
}
