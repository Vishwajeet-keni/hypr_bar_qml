import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Wayland

import "../assets"
import "../config"
import "../services"

Scope {
    id: root

    property real dropProgress: AppState.lowBattVisible ? 1.0 : 0.0

    Behavior on dropProgress {
        NumberAnimation {
            duration: AppState.lowBattVisible ? 460 : 280
            easing.type: Easing.BezierSpline
            easing.bezierCurve: AppState.lowBattVisible
                ? [0.38, 1.21, 0.22, 1.0, 1.0, 1.0]
                : [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]
        }
    }

    // Transparent click-outside backdrop (no hyprbar namespace so desktop isn't blurred)
    PanelWindow {
        id: backdropWin
        anchors { top: true; left: true; right: true; bottom: true }
        visible: AppState.lowBattVisible || root.dropProgress > 0.001
        color: "transparent"
        exclusiveZone: 0
        WlrLayershell.layer: WlrLayer.Top

        MouseArea {
            anchors.fill: parent
            enabled: AppState.lowBattVisible
            onClicked: AppState.lowBattVisible = false
        }
    }

    // Centered Liquid Glass Warning Card (shares hyprbar namespace for compositor blur)
    PanelWindow {
        id: cardWin

        readonly property int cardWidth: 134
        readonly property int cardPad: 8
        readonly property int cardRadius: 16
        readonly property int cardHeight: Math.max(168, Math.ceil(contentCol.implicitHeight) + cardPad * 2)
        readonly property int springPad: 12

        visible: AppState.lowBattVisible || root.dropProgress > 0.001
        implicitWidth: cardWidth + springPad * 2
        implicitHeight: cardHeight + springPad * 2
        color: "transparent"
        exclusiveZone: 0
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "hyprbar"

        Item {
            id: animWrapper
            anchors.centerIn: parent
            width: cardWin.cardWidth
            height: cardWin.cardHeight
            opacity: Math.max(0.0, Math.min(1.0, root.dropProgress * 1.8))

            transform: Scale {
                origin.x: animWrapper.width / 2
                origin.y: animWrapper.height / 2
                xScale: Math.max(0.15, 0.15 + 0.85 * root.dropProgress)
                yScale: Math.max(0.15, 0.15 + 0.85 * root.dropProgress)
            }

            // Outer Liquid Glass Card (alpha >= 0.76 so Hyprland ignorealpha blurs the whole popup, not just the button)
            Rectangle {
                id: card
                anchors.fill: parent
                radius: Math.max(
                    cardWin.cardRadius,
                    Math.min(width / 2, cardWin.cardRadius + (width / 2 - cardWin.cardRadius) * Math.max(0.0, 1.0 - root.dropProgress))
                )
                color: Qt.rgba(0.04, 0.045, 0.065, 0.76)
                border.color: Colors.menuBorder
                border.width: 1

                // Soft borderless top catch-light sheen
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: Math.max(1, parent.radius - 1)
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.10) }
                        GradientStop { position: 0.42; color: Qt.rgba(1, 1, 1, 0.02) }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                ColumnLayout {
                    id: contentCol
                    anchors.fill: parent
                    anchors.margins: cardWin.cardPad
                    spacing: 8
                    opacity: Math.max(0.0, Math.min(1.0, (root.dropProgress - 0.2) / 0.8))

                    // Open Liquid Glass Body
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 6

                        Item { Layout.fillHeight: true }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: PowerService.ready ? PowerService.batteryLvlIcon : Icons.battery.lvl[1]
                            color: Colors.batteryCritical
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: Vars.fontLogo
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: "Battery is low!"
                            color: Colors.menuTextPrimary
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: Vars.fontBase
                            font.bold: true
                            wrapMode: Text.WordWrap
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: "Please connect to charger"
                            color: Colors.menuTextMuted
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: Vars.fontBase
                            wrapMode: Text.WordWrap
                        }

                        Item { Layout.fillHeight: true }
                    }

                    // Liquid Glass Button (concentric radius = cardRadius - cardPad = 8px)
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 28
                        radius: Math.max(1, cardWin.cardRadius - cardWin.cardPad)
                        color: okMa.containsMouse ? Colors.menuSurfaceActiveBg : Colors.menuSurfaceHoverBg
                        border.color: okMa.containsMouse ? Colors.menuBorder : Colors.menuInnerActiveBorder
                        border.width: 1
                        scale: okMa.pressed ? 0.97 : 1.0

                        Behavior on color { ColorAnimation { duration: 120 } }
                        Behavior on border.color { ColorAnimation { duration: 120 } }
                        Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 1
                            radius: Math.max(1, parent.radius - 1)
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.08) }
                                GradientStop { position: 0.6; color: "transparent" }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "OK"
                            color: Colors.menuTextPrimary
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: Vars.fontBase
                            font.bold: true
                        }

                        MouseArea {
                            id: okMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: AppState.lowBattVisible = false
                        }
                    }
                }
            }
        }
    }
}