import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"
import "../../services"

Item {
    id: root

    readonly property int listHeight: !BluetoothService.powered
        ? 104
        : (BluetoothService.devices.length === 0 ? 44 : Math.min(180, Math.max(44, BluetoothService.devices.length * 40 - 4)))

    implicitWidth: 190
    implicitHeight: Math.ceil(mainCol.implicitHeight)

    ColumnLayout {
        id: mainCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 6

        SubPopupHeader {
            Layout.fillWidth: true
            title: "Bluetooth"
            icon: BluetoothService.powered ? Icons.bluetooth : Icons.bluetoothOff
            accentColor: Colors.macBlue
            showRefresh: BluetoothService.powered
            refreshing: BluetoothService.scanning
            showToggle: true
            toggleActive: BluetoothService.powered
            toggleBusy: BluetoothService.busy
            onBackClicked: AppState.openMenu("main")
            onToggleClicked: BluetoothService.togglePower()
            onRefreshClicked: BluetoothService.startScan()
        }

        Rectangle {
            visible: BluetoothService.powered && BluetoothService.scanning
            Layout.fillWidth: true
            Layout.preferredHeight: 22
            radius: height / 2
            color: Colors.menuSurfaceBg
            border.color: Colors.menuInnerBorder
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "Scanning..."
                color: Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 10
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.listHeight

            MenuOffState {
                anchors.centerIn: parent
                visible: !BluetoothService.powered
                icon: Icons.bluetoothOff
                message: "Bluetooth is off"
                onActionClicked: BluetoothService.togglePower()
            }

            Text {
                anchors.centerIn: parent
                visible: BluetoothService.powered && BluetoothService.devices.length === 0
                text: BluetoothService.scanning ? "Searching..." : "No devices"
                color: Colors.menuTextMuted
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 11
            }

            ListView {
                id: devList
                anchors.fill: parent
                visible: BluetoothService.powered && BluetoothService.devices.length > 0
                clip: true
                spacing: 4
                model: BluetoothService.devices

                delegate: MenuListRow {
                    required property var modelData
                    readonly property bool isDeviceBusy: BluetoothService.activeDeviceMac === modelData.mac

                    width: devList.width
                    icon: Icons.bluetooth
                    title: modelData.name
                    subtitle: {
                        if (isDeviceBusy) return "Working..."
                        if (modelData.connected) return "Connected"
                        return modelData.paired ? "Paired" : "Pair"
                    }
                    active: modelData.connected
                    mutedIcon: !modelData.paired
                    busy: BluetoothService.busy
                    showAction: modelData.paired
                    actionIcon: modelData.connected ? Icons.close : Icons.trash
                    actionBold: modelData.connected

                    onClicked: {
                        if (modelData.connected) {
                            BluetoothService.disconnectDevice(modelData.mac)
                        } else if (modelData.paired) {
                            BluetoothService.connectDevice(modelData.mac)
                        } else {
                            BluetoothService.pairAndConnect(modelData.mac)
                        }
                    }
                    onActionClicked: {
                        if (modelData.connected) {
                            BluetoothService.disconnectDevice(modelData.mac)
                        } else {
                            BluetoothService.removeDevice(modelData.mac)
                        }
                    }
                }
            }
        }
    }
}
