import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"
import "../../services"
import "../bar"

Item {
    id: root

    implicitWidth: 236
    implicitHeight: 208

    component IconBtn: GlassSurface {
        id: btn
        property string icon: ""
        property bool danger: false
        signal clicked()

        implicitWidth: 26
        implicitHeight: 26
        width: 26
        height: 26
        radius: 13
        hovered: ma.containsMouse
        baseColor: (danger && ma.containsMouse)
            ? Qt.rgba(1.0, 0.271, 0.227, 0.24)
            : (ma.containsMouse ? Colors.menuSurfaceHoverBg : Colors.menuSurfaceBg)
        rimColor: (danger && ma.containsMouse)
            ? Qt.rgba(1.0, 0.271, 0.227, 0.55)
            : (ma.containsMouse ? Colors.menuInnerActiveBorder : Colors.menuInnerBorder)
        scale: ma.pressed ? 0.92 : 1.0

        Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

        Text {
            anchors.centerIn: parent
            text: btn.icon
            color: (btn.danger && ma.containsMouse) ? Colors.macRed : Colors.menuTextPrimary
            font.family: Vars.iconFontFamily
            font.pixelSize: 12
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ── Top Row: Profile Toggle Pill & 3 Action Circles ──
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 26
            spacing: 5

            GlassSurface {
                id: proTogPill
                Layout.preferredHeight: 26
                Layout.preferredWidth: Math.max(58, proTogRow.implicitWidth + 14)
                Layout.alignment: Qt.AlignVCenter
                radius: height / 2
                hovered: proTogMa.containsMouse
                opacity: PowerService.busy ? 0.65 : 1.0
                scale: proTogMa.pressed ? 0.96 : 1.0

                Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }

                RowLayout {
                    id: proTogRow
                    anchors.centerIn: parent
                    spacing: 4

                    Battery {
                        fontSize: 11
                    }

                    Text {
                        visible: !PowerService.ready
                        text: Icons.battery[PowerService.profileString] || Icons.battery.lvl[4]
                        color: Colors.menuTextPrimary
                        font.family: Vars.iconFontFamily
                        font.pixelSize: 11
                    }

                    Text {
                        text: PowerService.profileLabel
                        color: Colors.menuTextPrimary
                        font.family: Vars.fontFamily
                        font.pixelSize: 10
                        font.weight: Vars.fontBoldWeight
                    }
                }

                MouseArea {
                    id: proTogMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: PowerService.cycleProfile()
                }
            }

            Item { Layout.fillWidth: true }

            IconBtn {
                icon: Icons.settings
                onClicked: { /* unlinked for now */ }
            }

            IconBtn {
                icon: Icons.lock
                onClicked: PowerService.lockScreen()
            }

            IconBtn {
                icon: Icons.power
                danger: true
                onClicked: AppState.openMenu("power")
            }
        }

        // ── Middle Row: Connectivity Stack (left) + Circular Media Player (right) ──
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                DoubleFeatureButton {
                    Layout.fillWidth: true
                    icon: NetworkService.wifiEnabled ? Icons.wifi : Icons.wifiOff
                    label: "Wi-Fi"
                    active: NetworkService.wifiEnabled
                    busy: NetworkService.wifiBusy
                    accentColor: Colors.macBlue
                    onToggled: NetworkService.toggleWifi()
                    onExpanded: AppState.openMenu("wifi")
                }

                DoubleFeatureButton {
                    Layout.fillWidth: true
                    icon: BluetoothService.powered ? Icons.bluetooth : Icons.bluetoothOff
                    label: "Bluetooth"
                    active: BluetoothService.powered
                    busy: BluetoothService.busy
                    accentColor: Colors.macBlue
                    onToggled: BluetoothService.togglePower()
                    onExpanded: AppState.openMenu("bluetooth")
                }

                DoubleFeatureButton {
                    Layout.fillWidth: true
                    icon: Icons.hotspot
                    label: "Hotspot"
                    active: NetworkService.hotspotActive
                    busy: NetworkService.hotspotBusy
                    accentColor: Colors.macGreen
                    onToggled: NetworkService.toggleHotspot()
                    onExpanded: AppState.openMenu("hotspot")
                }
            }

            // Circular Media Player Glass Tile (styled placeholder, unlinked)
            GlassSurface {
                Layout.preferredWidth: 100
                Layout.preferredHeight: 100
                Layout.alignment: Qt.AlignVCenter
                radius: width / 2
                sheenOpacity: 1.0

                // Subtle inner lens ring
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 6
                    radius: width / 2
                    color: "transparent"
                    border.color: Qt.rgba(1, 1, 1, 0.08)
                    border.width: 1
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 2

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: Icons.music
                        color: Colors.menuTextMuted
                        font.family: Vars.iconFontFamily
                        font.pixelSize: 10
                    }

                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: "Media\nPlayer"
                        color: Colors.menuTextPrimary
                        font.family: Vars.fontFamily
                        font.pixelSize: 10
                        font.weight: Vars.fontBoldWeight
                        lineHeight: 1.05
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 8

                        Text {
                            text: Icons.prevTrack
                            color: prevMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                            font.family: Vars.iconFontFamily
                            font.pixelSize: 10
                            MouseArea {
                                id: prevMa
                                anchors.fill: parent
                                anchors.margins: -4
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                            }
                        }

                        Rectangle {
                            Layout.preferredWidth: 26
                            Layout.preferredHeight: 26
                            radius: width / 2
                            color: playMa.containsMouse ? Colors.menuSurfaceActiveBg : Colors.menuPillBg
                            border.color: playMa.containsMouse ? Colors.menuInnerActiveBorder : Colors.menuInnerBorder
                            border.width: 1
                            scale: playMa.pressed ? 0.92 : 1.0

                            Behavior on color { ColorAnimation { duration: 120 } }
                            Behavior on border.color { ColorAnimation { duration: 120 } }
                            Behavior on scale { NumberAnimation { duration: 90 } }

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 1
                                radius: Math.max(1, parent.radius - 1)
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.22) }
                                    GradientStop { position: 0.55; color: "transparent" }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                anchors.horizontalCenterOffset: 1
                                text: Icons.play
                                color: Colors.menuTextPrimary
                                font.family: Vars.iconFontFamily
                                font.pixelSize: 10
                            }

                            MouseArea {
                                id: playMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                            }
                        }

                        Text {
                            text: Icons.nextTrack
                            color: nextMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                            font.family: Vars.iconFontFamily
                            font.pixelSize: 10
                            MouseArea {
                                id: nextMa
                                anchors.fill: parent
                                anchors.margins: -4
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }
                }
            }
        }

        // ── Bottom Row: Interactive Brightness & Volume Sliders ──
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5

            MenuSlider {
                Layout.fillWidth: true
                icon: Icons.brightness
                label: "Brightness"
                value: DeviceControlService.brightness
                minValue: 0.01
                enabled: DeviceControlService.brightnessAvailable
                onDraggingChanged: {
                    DeviceControlService.brightnessDragging = dragging
                    if (!dragging) DeviceControlService.refreshBrightness()
                }
                onValueChangedByUser: (v) => DeviceControlService.setBrightness(v)
            }

            MenuSlider {
                Layout.fillWidth: true
                icon: {
                    if (DeviceControlService.muted || DeviceControlService.volume <= 0.001) return Icons.volumeMuted
                    if (DeviceControlService.volume < 0.45) return Icons.volumeLow
                    return Icons.volume
                }
                label: "Volume"
                value: DeviceControlService.volume
                minValue: 0.0
                muted: DeviceControlService.muted
                showMuteAction: true
                enabled: DeviceControlService.audioReady
                onValueChangedByUser: (v) => DeviceControlService.setVolume(v)
                onMuteToggled: DeviceControlService.toggleMute()
            }
        }
    }
}
