import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"
import "../../services"

Item {
    id: root

    property string promptSsid: ""
    readonly property bool needsFocus: promptSsid !== ""

    readonly property int listHeight: !NetworkService.wifiEnabled
        ? 104
        : (NetworkService.networks.length === 0 ? 44 : Math.min(180, Math.max(44, NetworkService.networks.length * 40 - 4)))

    implicitWidth: 190
    implicitHeight: Math.ceil(mainCol.implicitHeight)

    function resetPrompt() {
        promptSsid = ""
        passwordField.text = ""
        passwordField.showPassword = false
        AppState.menuInputFocused = false
    }

    function openPasswordPrompt(ssid) {
        promptSsid = ssid
        passwordField.text = ""
        passwordField.showPassword = false
        AppState.menuInputFocused = true
        Qt.callLater(() => passwordField.focusInput())
    }

    function submitPassword() {
        const s = root.promptSsid
        const p = passwordField.text
        root.resetPrompt()
        NetworkService.connectWifi(s, p)
    }

    ColumnLayout {
        id: mainCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 6

        SubPopupHeader {
            Layout.fillWidth: true
            title: "Wi-Fi"
            icon: NetworkService.wifiEnabled ? Icons.wifi : Icons.wifiOff
            accentColor: Colors.macBlue
            showRefresh: NetworkService.wifiEnabled
            refreshing: NetworkService.scanning
            showToggle: true
            toggleActive: NetworkService.wifiEnabled
            toggleBusy: NetworkService.wifiBusy
            onBackClicked: {
                root.resetPrompt()
                AppState.openMenu("main")
            }
            onToggleClicked: NetworkService.toggleWifi()
            onRefreshClicked: NetworkService.scanWifi(true)
        }

        Rectangle {
            visible: root.promptSsid !== ""
            Layout.fillWidth: true
            Layout.preferredHeight: 68
            radius: 14
            color: Colors.menuSurfaceActiveBg
            border.color: Colors.menuInnerActiveBorder
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 5

                Text {
                    text: root.promptSsid
                    color: Colors.menuTextPrimary
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 11
                    font.bold: true
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    MenuInputPill {
                        id: passwordField
                        Layout.fillWidth: true
                        Layout.preferredHeight: 26
                        password: true
                        onInputFocusedChanged: AppState.menuInputFocused = inputFocused || (root.promptSsid !== "")
                        onEscaped: root.resetPrompt()
                        onSubmitted: root.submitPassword()
                    }

                    Rectangle {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 26
                        radius: height / 2
                        color: joinMa.containsMouse ? Colors.macBlueHover : Colors.macBlue

                        Text {
                            anchors.centerIn: parent
                            text: "Join"
                            color: "#ffffff"
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: 10
                            font.bold: true
                        }
                        MouseArea {
                            id: joinMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.submitPassword()
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 26
                        radius: height / 2
                        color: cancelMa.containsMouse ? Colors.menuSurfaceHoverBg : Colors.menuSurfaceBg
                        border.color: Colors.menuInnerBorder
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: Icons.close
                            color: Colors.menuTextMuted
                            font.family: "JetBrains Mono Nerd Font"
                            font.pixelSize: 10
                        }
                        MouseArea {
                            id: cancelMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.resetPrompt()
                        }
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.listHeight

            MenuOffState {
                anchors.centerIn: parent
                visible: !NetworkService.wifiEnabled
                icon: Icons.wifiOff
                message: "Wi-Fi is off"
                onActionClicked: NetworkService.toggleWifi()
            }

            Text {
                anchors.centerIn: parent
                visible: NetworkService.wifiEnabled && NetworkService.networks.length === 0
                text: NetworkService.scanning ? "Scanning..." : "No networks"
                color: Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 11
            }

            ListView {
                id: netList
                anchors.fill: parent
                visible: NetworkService.wifiEnabled && NetworkService.networks.length > 0
                clip: true
                spacing: 4
                model: NetworkService.networks

                delegate: MenuListRow {
                    id: rowCard
                    required property var modelData
                    width: netList.width
                    icon: Icons.wifi
                    title: modelData.ssid
                    badgeIcon: (modelData.security !== "" && modelData.security !== "--") ? Icons.lock : ""
                    subtitle: {
                        if (modelData.active) return "Connected · " + modelData.signal + "%"
                        return (modelData.saved ? "Saved · " : "") + modelData.signal + "%"
                    }
                    active: modelData.active
                    showAction: modelData.active || modelData.saved
                    actionIcon: modelData.active ? Icons.close : Icons.trash
                    actionBold: modelData.active

                    onClicked: {
                        if (modelData.active) {
                            NetworkService.disconnectWifi(modelData.ssid)
                        } else if (modelData.saved || !modelData.security || modelData.security === "--") {
                            NetworkService.connectWifi(modelData.ssid, "")
                        } else {
                            root.openPasswordPrompt(modelData.ssid)
                        }
                    }
                    onActionClicked: {
                        if (modelData.active) {
                            NetworkService.disconnectWifi(modelData.ssid)
                        } else {
                            NetworkService.forgetWifi(modelData.ssid)
                        }
                    }
                }
            }
        }
    }
}
