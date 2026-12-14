import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"
import "../../services"

Item {
    id: root

    readonly property bool needsFocus: ssidField.inputFocused || pskField.inputFocused

    implicitWidth: 190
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
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 26
            radius: height / 2
            color: NetworkService.hotspotActive ? Colors.menuSurfaceActiveBg : Colors.menuSurfaceBg
            border.color: NetworkService.hotspotActive ? Colors.menuInnerActiveBorder : Colors.menuInnerBorder
            border.width: 1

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
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 11
                    font.bold: NetworkService.hotspotActive
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: NetworkService.wifiIfname || "wlan"
                    color: Colors.menuTextMuted
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 10
                }
            }
        }

        // SSID input pill
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                text: "SSID"
                color: Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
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
        }

        // Password input pill
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                text: "Password (8+ chars)"
                color: Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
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

        // Band selector pills
        RowLayout {
            Layout.fillWidth: true
            spacing: 5
            opacity: NetworkService.hotspotActive ? 0.6 : 1.0

            Text {
                text: "Band"
                color: Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 10
                Layout.fillWidth: true
            }

            Repeater {
                model: [
                    { label: "2.4G", value: "bg" },
                    { label: "5G",   value: "a" }
                ]
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool selected: NetworkService.hotspotBand === modelData.value
                    Layout.preferredWidth: 44
                    Layout.preferredHeight: 24
                    radius: height / 2
                    color: selected ? Colors.macBlue : Colors.menuSurfaceBg
                    border.color: selected ? Qt.rgba(1, 1, 1, 0.24) : Colors.menuInnerBorder
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: selected ? "#ffffff" : Colors.menuTextMuted
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 10
                        font.bold: selected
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

        // Primary toggle pill
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 29
            radius: height / 2
            color: {
                if (NetworkService.hotspotActive) {
                    return hsBtnMa.containsMouse ? Qt.rgba(1.0, 0.271, 0.227, 0.28) : Qt.rgba(1.0, 0.271, 0.227, 0.16)
                }
                return hsBtnMa.containsMouse ? Qt.rgba(0.188, 0.820, 0.345, 0.9) : Colors.macGreen
            }
            border.color: NetworkService.hotspotActive ? Qt.rgba(1.0, 0.271, 0.227, 0.55) : Qt.rgba(1, 1, 1, 0.20)
            border.width: 1
            opacity: NetworkService.hotspotBusy ? 0.6 : 1.0

            Text {
                anchors.centerIn: parent
                text: {
                    if (NetworkService.hotspotBusy) return "Applying..."
                    return NetworkService.hotspotActive ? "Stop Hotspot" : "Start Hotspot"
                }
                color: NetworkService.hotspotActive ? Colors.macRed : "#ffffff"
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 11
                font.bold: true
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
