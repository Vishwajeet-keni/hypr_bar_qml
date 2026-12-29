import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"
import "../../services"

Item {
    id: root

    readonly property bool needsFocus: ssidField.inputFocused || pskField.inputFocused

    implicitWidth: 228
    implicitHeight: Math.ceil(mainCol.implicitHeight)

    ColumnLayout {
        id: mainCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 5

        SubPopupHeader {
            Layout.fillWidth: true
            title: "Hotspot"
            icon: Icons.hotspot
            accentColor: Colors.macGreen
            showToggle: true
            toggleActive: NetworkService.hotspotActive
            toggleBusy: NetworkService.hotspotBusy
            onBackClicked: AppState.openMenu("main")
            onToggleClicked: NetworkService.toggleHotspot()
        }

        // Status pill
        GlassSurface {
            Layout.fillWidth: true
            Layout.preferredHeight: 28
            radius: height / 2
            active: NetworkService.hotspotActive

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 9
                anchors.rightMargin: 9
                spacing: 6

                Rectangle {
                    width: 7
                    height: 7
                    radius: 4
                    color: NetworkService.hotspotActive ? Colors.macGreen : Colors.menuTextMuted
                }

                Text {
                    text: NetworkService.hotspotActive ? NetworkService.hotspotSsid : "Inactive"
                    color: Colors.menuTextPrimary
                    font.family: Vars.fontFamily
                    font.pixelSize: 11
                    font.weight: NetworkService.hotspotActive ? Vars.fontBoldWeight : Vars.fontWeight
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: NetworkService.wifiIfname || "wlan"
                    color: Colors.menuTextMuted
                    font.family: Vars.fontFamily
                    font.pixelSize: 10
                }
            }
        }

        // SSID & Password floating glass card island
        GlassSurface {
            Layout.fillWidth: true
            Layout.preferredHeight: credsCol.implicitHeight + 16
            radius: 14

            ColumnLayout {
                id: credsCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 4

                Text {
                    text: "SSID"
                    color: Colors.menuTextMuted
                    font.family: Vars.fontFamily
                    font.pixelSize: 10
                }

                MenuInputPill {
                    id: ssidField
                    Layout.fillWidth: true
                    text: NetworkService.hotspotSsid
                    enabled: !NetworkService.hotspotActive
                    onTextChanged: NetworkService.hotspotSsid = text
                    onInputFocusedChanged: AppState.menuInputFocused = ssidField.inputFocused || pskField.inputFocused
                }

                Text {
                    text: "Password (8+ chars)"
                    color: Colors.menuTextMuted
                    font.family: Vars.fontFamily
                    font.pixelSize: 10
                }

                MenuInputPill {
                    id: pskField
                    Layout.fillWidth: true
                    password: true
                    text: NetworkService.hotspotPassword
                    enabled: !NetworkService.hotspotActive
                    onTextChanged: NetworkService.hotspotPassword = text
                    onInputFocusedChanged: AppState.menuInputFocused = ssidField.inputFocused || pskField.inputFocused
                }
            }
        }

        // Band selector floating glass island
        GlassSurface {
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            radius: height / 2
            opacity: NetworkService.hotspotActive ? 0.6 : 1.0

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 3
                spacing: 5

                Text {
                    text: "Band"
                    color: Colors.menuTextPrimary
                    font.family: Vars.fontFamily
                    font.pixelSize: 10
                    Layout.fillWidth: true
                }

                Rectangle {
                    Layout.preferredWidth: 96
                    Layout.preferredHeight: 26
                    radius: height / 2
                    color: Qt.rgba(0, 0, 0, 0.22)
                    border.color: Colors.menuInnerBorder
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 2
                        spacing: 2

                        Repeater {
                            model: [
                                { label: "2.4G", value: "bg" },
                                { label: "5G",   value: "a" }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool selected: NetworkService.hotspotBand === modelData.value
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: height / 2
                                color: selected ? Colors.macBlue : "transparent"
                                border.color: selected ? Qt.rgba(1, 1, 1, 0.28) : "transparent"
                                border.width: 1
                                Behavior on color { ColorAnimation { duration: 130 } }

                                Rectangle {
                                    visible: parent.selected
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    radius: Math.max(1, parent.radius - 1)
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.26) }
                                        GradientStop { position: 0.5; color: "transparent" }
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: selected ? "#ffffff" : Colors.menuTextMuted
                                    font.family: Vars.fontFamily
                                    font.pixelSize: 10
                                    font.weight: selected ? Vars.fontBoldWeight : Vars.fontWeight
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: !NetworkService.hotspotActive
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: NetworkService.hotspotBand = modelData.value
                                }
                            }
                        }
                    }
                }
            }
        }

        // Primary toggle pill
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 30
            radius: height / 2
            color: {
                if (NetworkService.hotspotActive) {
                    return hsBtnMa.containsMouse ? Qt.rgba(1.0, 0.271, 0.227, 0.28) : Qt.rgba(1.0, 0.271, 0.227, 0.16)
                }
                return hsBtnMa.containsMouse ? Qt.rgba(0.188, 0.820, 0.345, 0.92) : Colors.macGreen
            }
            border.color: NetworkService.hotspotActive ? Qt.rgba(1.0, 0.271, 0.227, 0.55) : Qt.rgba(1, 1, 1, 0.28)
            border.width: 1
            opacity: NetworkService.hotspotBusy ? 0.6 : 1.0
            scale: hsBtnMa.pressed ? 0.97 : 1.0
            Behavior on color { ColorAnimation { duration: 120 } }
            Behavior on scale { NumberAnimation { duration: 90 } }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: Math.max(1, parent.radius - 1)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, NetworkService.hotspotActive ? 0.14 : 0.28) }
                    GradientStop { position: 0.5; color: "transparent" }
                }
            }

            Text {
                anchors.centerIn: parent
                text: {
                    if (NetworkService.hotspotBusy) return "Applying..."
                    return NetworkService.hotspotActive ? "Stop Hotspot" : "Start Hotspot"
                }
                color: NetworkService.hotspotActive ? Colors.macRed : "#ffffff"
                font.family: Vars.fontFamily
                font.pixelSize: 11
                font.weight: Vars.fontBoldWeight
            }

            MouseArea {
                id: hsBtnMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: NetworkService.toggleHotspot()
            }
        }
    }
}
