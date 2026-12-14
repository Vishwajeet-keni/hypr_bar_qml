import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell

import "../config"
import "../modules/menu"
import "../services"

PopupWindow {
    id: root

    property var anchorWindow
    property string currentRoute: "main"
    property bool morphReady: false

    readonly property bool open: AppState.anyMenuOpen
    readonly property int cardPad: 10
    readonly property int maxCardWidth: 256
    readonly property int maxCardHeight: 332
    readonly property int edgeMargin: 24
    readonly property int surfaceWidth: maxCardWidth + edgeMargin * 2
    readonly property int surfaceHeight: maxCardHeight + edgeMargin * 2
    readonly property int barWidth: anchorWindow ? anchorWindow.width : 1920
    readonly property int barHeight: anchorWindow ? anchorWindow.height : 22
    readonly property real iconScreenX: AppState.menuIconCenterX > 0
        ? AppState.menuIconCenterX
        : (AppState.menuAnchorX + AppState.menuAnchorWidth / 2)

    readonly property Item activeView: stackView.currentItem
    readonly property string activeError: {
        switch (currentRoute) {
        case "wifi":      return NetworkService.wifiError
        case "bluetooth": return BluetoothService.lastError
        case "hotspot":   return NetworkService.hotspotError
        default:          return ""
        }
    }

    // Right-align glassCard under the Menu button; fixed surface prevents Wayland resize jitter
    readonly property int computedAnchorX: Math.max(
        0,
        Math.min(barWidth - surfaceWidth + 8, Math.round(iconScreenX - surfaceWidth + edgeMargin + 18))
    )

    readonly property real originX: Math.max(
        18,
        Math.min(glassCard.width - 18, iconScreenX - (computedAnchorX + surfaceWidth - edgeMargin - glassCard.width))
    )

    anchor.window: anchorWindow
    anchor.rect.x: computedAnchorX
    anchor.rect.y: barHeight
    anchor.adjustment: PopupAdjustment.SlideX

    grabFocus: !!(activeView && activeView.needsFocus)
    implicitWidth: surfaceWidth
    implicitHeight: surfaceHeight
    visible: open || glassCard.opacity > 0.001 || openAnim.running || closeAnim.running
    color: "transparent"
    // Do not bind Region.item to glassCard directly: Scale/Translate in transform shrinks the Wayland input mask
    mask: Region {
        x: Math.round(glassCard.x)
        y: Math.round(glassCard.y)
        width: root.open ? Math.ceil(glassCard.width) : 0
        height: root.open ? Math.ceil(glassCard.height) : 0
        radius: Math.round(glassCard.radius)
    }

    Component { id: mainComp; MenuMainCard {} }
    Component { id: wifiComp; WifiCard {} }
    Component { id: btComp; BluetoothCard {} }
    Component { id: hotspotComp; HotspotCard {} }
    Component { id: powerComp; PowerCard {} }

    function componentForRoute(route) {
        switch (route) {
        case "wifi":      return wifiComp
        case "bluetooth": return btComp
        case "hotspot":   return hotspotComp
        case "power":     return powerComp
        default:          return mainComp
        }
    }

    function syncRoute(target, immediate) {
        const comp = componentForRoute(target)
        if (target === "main") {
            if (stackView.depth > 1) {
                stackView.pop(null, immediate ? StackView.Immediate : StackView.PopTransition)
            } else if (currentRoute !== "main") {
                stackView.replace(null, comp, immediate ? StackView.Immediate : StackView.PopTransition)
            }
        } else if (immediate) {
            if (stackView.depth > 1) stackView.pop(null, StackView.Immediate)
            stackView.push(comp, StackView.Immediate)
        } else if (stackView.depth === 1 && currentRoute === "main") {
            stackView.push(comp)
        } else if (currentRoute !== target) {
            stackView.replace(comp)
        }
        currentRoute = target
    }

    Connections {
        target: AppState
        function onActiveMenuPopupChanged() {
            const target = AppState.activeMenuPopup
            if (target !== "") {
                const wasVisible = root.visible
                closeAnim.stop()
                if (!wasVisible) {
                    root.morphReady = false
                    cardScale.xScale = 0.78
                    cardScale.yScale = 0.35
                    glassCard.yOffset = -14
                    glassCard.opacity = 0.0
                    glassCard.radius = 28
                }
                root.syncRoute(target, !wasVisible)
                openAnim.restart()
                if (!wasVisible) {
                    Qt.callLater(() => { if (root.open) root.morphReady = true })
                }
            } else {
                AppState.menuInputFocused = false
                if (root.activeView && root.activeView.resetPrompt) {
                    root.activeView.resetPrompt()
                }
                openAnim.stop()
                closeAnim.restart()
            }
        }
    }

    onVisibleChanged: {
        if (!visible) {
            root.morphReady = false
            if (stackView.depth > 1) {
                stackView.pop(null, StackView.Immediate)
            } else if (root.currentRoute !== "main") {
                stackView.replace(null, mainComp, StackView.Immediate)
            }
            root.currentRoute = "main"
        }
    }

    // ── Fluid Water-Drop Open & Snappy Retract ──
    ParallelAnimation {
        id: openAnim
        NumberAnimation { target: cardScale; property: "xScale"; to: 1.0; duration: 320; easing.type: Easing.OutCubic }
        NumberAnimation { target: cardScale; property: "yScale"; to: 1.0; duration: 340; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
        NumberAnimation { target: glassCard; property: "yOffset"; to: 0; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0] }
        NumberAnimation { target: glassCard; property: "opacity"; to: 1.0; duration: 240; easing.type: Easing.OutCubic }
        NumberAnimation { target: glassCard; property: "radius"; to: 18; duration: 320; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: closeAnim
        NumberAnimation { target: cardScale; property: "xScale"; to: 0.85; duration: 190; easing.type: Easing.InCubic }
        NumberAnimation { target: cardScale; property: "yScale"; to: 0.50; duration: 190; easing.type: Easing.InCubic }
        NumberAnimation { target: glassCard; property: "yOffset"; to: -12; duration: 190; easing.type: Easing.InQuad }
        NumberAnimation { target: glassCard; property: "opacity"; to: 0.0; duration: 180; easing.type: Easing.InCubic }
        NumberAnimation { target: glassCard; property: "radius"; to: 28; duration: 190; easing.type: Easing.InCubic }
    }

    // ── Morphed Frosted Glass Card ──
    Rectangle {
        id: glassCard

        property real yOffset: -14

        anchors.right: parent.right
        anchors.rightMargin: root.edgeMargin
        anchors.top: parent.top
        anchors.topMargin: 8

        width: Math.max(190, (root.activeView ? root.activeView.implicitWidth : 236) + root.cardPad * 2)
        height: Math.max(120, (root.activeView ? root.activeView.implicitHeight : 202) + root.cardPad * 2
            + (root.activeError !== "" ? errBanner.implicitHeight + 6 : 0))
        radius: 18
        opacity: 0.0
        color: Colors.menuGlassBg
        border.color: Qt.rgba(1, 1, 1, 0.22)
        border.width: 1

        Behavior on width {
            enabled: root.morphReady
            NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0] }
        }
        Behavior on height {
            enabled: root.morphReady
            NumberAnimation { duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0] }
        }

        transform: [
            Scale {
                id: cardScale
                origin.x: root.originX
                origin.y: 0
                xScale: 0.78
                yScale: 0.35
            },
            Translate {
                y: glassCard.yOffset
            }
        ]

        // Soft top-edge catch-light sheen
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

        HoverHandler {
            onHoveredChanged: {
                if (!root.open) return
                if (hovered) {
                    AppState.cancelMenuClose()
                } else {
                    AppState.scheduleMenuClose()
                }
            }
        }

        Keys.onEscapePressed: (event) => {
            if (root.currentRoute !== "main") {
                AppState.openMenu("main")
            } else {
                AppState.closeAllMenus()
            }
            event.accepted = true
        }

        // True rounded-corner clipping for sliding StackView views
        Rectangle {
            id: roundedMask
            anchors.fill: parent
            radius: glassCard.radius
            visible: false
            layer.enabled: true
        }

        Item {
            id: clipContent
            anchors.fill: parent
            layer.enabled: true
            layer.smooth: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: roundedMask
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: root.cardPad
                spacing: 6

                StackView {
                    id: stackView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    initialItem: mainComp

                    pushEnter: Transition {
                        SequentialAnimation {
                            PropertyAction { property: "opacity"; value: 0.0 }
                            PropertyAction { property: "scale"; value: 0.95 }
                            PropertyAction { property: "x"; value: 24 }
                            PauseAnimation { duration: 40 }
                            ParallelAnimation {
                                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 220; easing.type: Easing.OutCubic }
                                NumberAnimation { property: "scale"; from: 0.95; to: 1.0; duration: 260; easing.type: Easing.OutCubic }
                                NumberAnimation { property: "x"; from: 24; to: 0; duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0] }
                            }
                        }
                    }

                    pushExit: Transition {
                        ParallelAnimation {
                            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 140; easing.type: Easing.OutQuad }
                            NumberAnimation { property: "scale"; from: 1.0; to: 0.94; duration: 180; easing.type: Easing.OutCubic }
                            NumberAnimation { property: "x"; from: 0; to: -20; duration: 180; easing.type: Easing.OutCubic }
                        }
                    }

                    popEnter: Transition {
                        SequentialAnimation {
                            PropertyAction { property: "opacity"; value: 0.0 }
                            PropertyAction { property: "scale"; value: 0.95 }
                            PropertyAction { property: "x"; value: -24 }
                            PauseAnimation { duration: 40 }
                            ParallelAnimation {
                                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 220; easing.type: Easing.OutCubic }
                                NumberAnimation { property: "scale"; from: 0.95; to: 1.0; duration: 260; easing.type: Easing.OutCubic }
                                NumberAnimation { property: "x"; from: -24; to: 0; duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0] }
                            }
                        }
                    }

                    popExit: Transition {
                        ParallelAnimation {
                            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 140; easing.type: Easing.OutQuad }
                            NumberAnimation { property: "scale"; from: 1.0; to: 0.94; duration: 180; easing.type: Easing.OutCubic }
                            NumberAnimation { property: "x"; from: 0; to: 20; duration: 180; easing.type: Easing.OutCubic }
                        }
                    }

                    replaceEnter: stackView.pushEnter
                    replaceExit: stackView.pushExit
                }

                Rectangle {
                    id: errBanner
                    visible: root.activeError !== ""
                    Layout.fillWidth: true
                    Layout.preferredHeight: errText.implicitHeight + 8
                    radius: 10
                    color: Qt.rgba(1.0, 0.271, 0.227, 0.16)
                    border.color: Qt.rgba(1.0, 0.271, 0.227, 0.55)
                    border.width: 1

                    Text {
                        id: errText
                        anchors.fill: parent
                        anchors.margins: 4
                        text: root.activeError
                        color: Colors.macRed
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 10
                        wrapMode: Text.Wrap
                    }
                }
            }
        }
    }
}
