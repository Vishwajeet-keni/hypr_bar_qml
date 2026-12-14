import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"
import "../../services"

Item {
    id: root
    implicitWidth: row1.implicitWidth + 8
    implicitHeight: Vars.btnSize

    readonly property bool hovered: pillHover.hovered || ma.containsMouse

    function updateAnchor() {
        const p = root.mapToItem(null, 0, 0)
        AppState.menuAnchorX = p.x
        AppState.menuAnchorWidth = root.width
        const iconCenter = menuIconText.mapToItem(null, menuIconText.width / 2, menuIconText.height / 2)
        AppState.menuIconCenterX = iconCenter.x
    }
    onXChanged: updateAnchor()
    onWidthChanged: updateAnchor()
    Component.onCompleted: Qt.callLater(updateAnchor)

    Connections {
        target: root.parent
        function onXChanged() { root.updateAnchor() }
        function onWidthChanged() { root.updateAnchor() }
    }

    Connections {
        target: menuIconText
        function onXChanged() { root.updateAnchor() }
    }

    // Single source of truth for the reveal motion - the width-grow and
    // the spacing-open animate in lockstep because they share these,
    // not because their numbers happen to match by coincidence.
    readonly property int revealDuration: 200
    readonly property int fadeDuration: 150
    readonly property int revealEasing: Easing.OutCubic

    Rectangle {
        id: rectangle1
        anchors.fill: parent
        radius: height / 2.5
        color: (root.hovered || AppState.anyMenuOpen) ? Colors.glassBg : "transparent"
        border.color: (root.hovered || AppState.anyMenuOpen) ? Colors.glassBorder : "transparent"
        border.width: 1
        Behavior on color { ColorAnimation { duration: root.fadeDuration } }
        Behavior on border.color { ColorAnimation { duration: root.fadeDuration } }

        RowLayout {
            id: row1
            anchors.centerIn: parent
            spacing: root.hovered ? 6 : 0
            Behavior on spacing { NumberAnimation { duration: root.revealDuration; easing.type: root.revealEasing } }

            Item {
                id: revealItem
                Layout.alignment: Qt.AlignVCenter
                clip: true
                implicitHeight: row2.implicitHeight + 4
                implicitWidth: root.hovered ? row2.implicitWidth + 8 : 0
                Behavior on implicitWidth { NumberAnimation { duration: root.revealDuration; easing.type: root.revealEasing } }

                RowLayout {
                    id: row2
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        text: NetworkService.wifiEnabled ? Icons.wifi : Icons.wifiOff
                        color: NetworkService.wifiEnabled ? Colors.textPrimary : Colors.textMuted
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: Vars.fontSm
                    }
                    Text {
                        text: BluetoothService.powered ? Icons.bluetooth : Icons.bluetoothOff
                        color: BluetoothService.powered ? Colors.textPrimary : Colors.textMuted
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: Vars.fontSm
                    }
                }
            }

            Text {
                id: menuIconText
                text: Icons.menu
                color: AppState.anyMenuOpen ? Colors.accentMauve : Colors.textPrimary
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: Vars.fontBase + 3
            }
        }
    }

    HoverHandler {
        id: pillHover
        onHoveredChanged: {
            if (hovered) {
                AppState.cancelMenuClose()
            } else {
                AppState.scheduleMenuClose()
            }
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.updateAnchor()
            AppState.toggleMainMenu()
        }
    }
}
