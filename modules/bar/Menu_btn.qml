import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

import "../../assets"
import "../../config"
import "../../services"

Item {
    id: root
    implicitWidth: row1.implicitWidth + 8
    implicitHeight: Vars.btnSize

    readonly property bool hovered: pillHover.hovered || ma.containsMouse
    property bool expandRight: false

    function updateAnchor() {
        const p = root.mapToItem(null, 0, 0)
        AppState.menuAnchorX = p.x
        AppState.menuAnchorWidth = root.width
        const iconCenter = menuIconText.mapToItem(null, menuIconText.width / 2, menuIconText.height / 2)
        AppState.menuIconCenterX = iconCenter.x
        // Decide side while idle so the pill never flips direction mid-hover animation
        if (!root.hovered && root.parent && root.parent.parent && root.parent.parent.width > 0) {
            root.expandRight = (p.x + root.width / 2) < (root.parent.parent.width / 2)
        }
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
        readonly property bool shown: root.hovered || AppState.anyMenuOpen
        radius: height / 2
        color: shown ? Colors.menuGlassBg : "transparent"
        border.color: shown ? Colors.menuBorder : "transparent"
        border.width: 1
        Behavior on color { ColorAnimation { duration: root.fadeDuration } }
        Behavior on border.color { ColorAnimation { duration: root.fadeDuration } }

        // Layered Liquid Glass inner hairline & top-down specular sheen
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: Math.max(1, parent.radius - 1)
            opacity: rectangle1.shown ? 1.0 : 0.0
            border.color: Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
            gradient: Gradient {
                GradientStop { position: 0.0; color: Colors.menuSheenTop }
                GradientStop { position: 0.42; color: Colors.menuSheenMid }
                GradientStop { position: 0.85; color: "transparent" }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.04) }
            }
            Behavior on opacity { NumberAnimation { duration: root.fadeDuration; easing.type: Easing.OutCubic } }
        }

        RowLayout {
            id: row1
            anchors.centerIn: parent
            layoutDirection: root.expandRight ? Qt.RightToLeft : Qt.LeftToRight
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
                    layoutDirection: Qt.LeftToRight
                    spacing: 6
                    Text {
                        text: NetworkService.wifiEnabled ? Icons.wifi : Icons.wifiOff
                        color: NetworkService.wifiEnabled ? Colors.textPrimary : Colors.textMuted
                        font.family: Vars.iconFontFamily
                        font.pixelSize: Vars.fontSm
                    }
                    Text {
                        text: BluetoothService.powered ? Icons.bluetooth : Icons.bluetoothOff
                        color: BluetoothService.powered ? Colors.textPrimary : Colors.textMuted
                        font.family: Vars.iconFontFamily
                        font.pixelSize: Vars.fontSm
                    }
                }
            }

            // Classic half-solid 14x12 Nintendo Switch Joy-Con pair (matches 12px Battery height)
            // Left Joy-Con uses OddEvenFill so the stick dot is a real transparent cutout over any wallpaper.
            Item {
                id: menuIconText
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: 14
                implicitHeight: 12

                property color iconColor: AppState.anyMenuOpen ? Colors.accentMauve : "#ECECEC"
                Behavior on iconColor { ColorAnimation { duration: root.fadeDuration } }

                // Left Joy-Con (solid with real transparent top analog stick cutout)
                Shape {
                    preferredRendererType: Shape.CurveRenderer
                    antialiasing: true
                    x: 0
                    y: 0
                    width: 6
                    height: 12

                    ShapePath {
                        fillColor: menuIconText.iconColor
                        strokeColor: "transparent"
                        fillRule: ShapePath.OddEvenFill
                        PathSvg {
                            path: "M 3 0 H 5 A 1 1 0 0 1 6 1 V 11 A 1 1 0 0 1 5 12 H 3 A 3 3 0 0 1 0 9 V 3 A 3 3 0 0 1 3 0 Z"
                        }
                        PathAngleArc {
                            centerX: 3
                            centerY: 4
                            radiusX: 1.05
                            radiusY: 1.05
                            startAngle: 0
                            sweepAngle: 360
                        }
                    }
                }

                // Right Joy-Con (crisp 1px outline with solid bottom analog stick)
                Rectangle {
                    x: 8
                    y: 0
                    width: 6
                    height: 12
                    color: "transparent"
                    border.color: menuIconText.iconColor
                    border.width: 1
                    topLeftRadius: 1
                    bottomLeftRadius: 1
                    topRightRadius: 3
                    bottomRightRadius: 3

                    Shape {
                        preferredRendererType: Shape.CurveRenderer
                        antialiasing: true
                        x: 2
                        y: 7
                        width: 2
                        height: 2
                        ShapePath {
                            fillColor: menuIconText.iconColor
                            strokeColor: "transparent"
                            PathAngleArc {
                                centerX: 1
                                centerY: 1
                                radiusX: 1
                                radiusY: 1
                                startAngle: 0
                                sweepAngle: 360
                            }
                        }
                    }
                }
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
