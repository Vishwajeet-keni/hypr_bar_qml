import QtQuick
import QtQuick.Layouts

import "../../config"

Rectangle {
    id: slider

    property string icon: ""
    property string label: ""
    property real value: 0.5
    property real minValue: 0.0
    property bool muted: false
    property bool showMuteAction: false
    property bool enabled: true
    property bool dragging: trackMa.pressed
    property real _wheelTarget: -1

    signal valueChangedByUser(real newValue)
    signal muteToggled()

    Timer {
        id: wheelSyncTimer
        interval: 150
        repeat: false
        onTriggered: slider._wheelTarget = -1
    }

    property real displayedValue: muted ? 0.0 : Math.max(0.0, Math.min(1.0, value))
    Behavior on displayedValue {
        enabled: !slider.dragging
        NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
    }

    implicitHeight: 28
    height: 28
    radius: height / 2
    color: Colors.menuSurfaceBg
    border.color: (trackMa.containsMouse || trackMa.pressed) ? Colors.menuInnerActiveBorder : Colors.menuInnerBorder
    border.width: 1
    opacity: enabled ? 1.0 : 0.5
    clip: true

    Behavior on border.color { ColorAnimation { duration: 130 } }

    // Subtle top specular sheen on unfilled glass track
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(1, parent.radius - 1)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Colors.menuSheenTop }
            GradientStop { position: 0.45; color: "transparent" }
        }
    }

    function applyPointer(mouseX) {
        if (!slider.enabled) return
        wheelSyncTimer.stop()
        slider._wheelTarget = -1
        const halfH = slider.height / 2
        const usable = Math.max(1, slider.width - slider.height)
        const raw = (mouseX - halfH) / usable
        const clamped = Math.max(slider.minValue, Math.min(1.0, raw))
        slider.valueChangedByUser(clamped)
    }

    WheelHandler {
        enabled: slider.enabled
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (event) => {
            const rawY = event.angleDelta.y !== 0 ? event.angleDelta.y : event.pixelDelta.y * 2
            if (rawY === 0) return
            const step = (rawY / 120.0) * 0.05
            const base = (wheelSyncTimer.running && slider._wheelTarget >= 0)
                ? slider._wheelTarget
                : (slider.muted ? 0.0 : slider.value)
            const next = Math.max(slider.minValue, Math.min(1.0, base + step))
            slider._wheelTarget = next
            wheelSyncTimer.restart()
            slider.valueChangedByUser(next)
            event.accepted = true
        }
    }

    // Light label layer (visible over the unfilled dark glass track)
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 6

        Text {
            text: slider.icon
            color: slider.muted ? Colors.macRed : Colors.menuTextPrimary
            font.family: Vars.iconFontFamily
            font.pixelSize: 11
        }
        Text {
            text: slider.label
            color: Colors.menuTextPrimary
            font.family: Vars.fontFamily
            font.pixelSize: 11
            Layout.fillWidth: true
            elide: Text.ElideRight
        }
        Text {
            text: slider.muted ? "Mute" : (Math.round(slider.displayedValue * 100) + "%")
            color: slider.muted ? Colors.macRed : Colors.menuTextMuted
            font.family: Vars.fontFamily
            font.pixelSize: 10
            font.features: Vars.tabularFeatures
        }
    }

    // Frosted white fill pill with clipped dark inverse-contrast text
    Item {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: slider.height + Math.max(0, slider.width - slider.height) * slider.displayedValue
        clip: true

        Rectangle {
            width: parent.width
            height: parent.height
            radius: height / 2
            color: slider.muted
                ? Qt.rgba(1, 1, 1, 0.25)
                : ((trackMa.containsMouse || trackMa.pressed) ? Qt.rgba(1, 1, 1, 0.94) : Qt.rgba(1, 1, 1, 0.84))
            border.color: slider.muted ? "transparent" : Qt.rgba(1, 1, 1, 0.55)
            border.width: 1
            Behavior on color { ColorAnimation { duration: 120 } }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: Math.max(1, parent.radius - 1)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.35) }
                    GradientStop { position: 0.45; color: "transparent" }
                }
            }
        }

        // Exact-width inverse dark text clipped to fill width
        Item {
            width: slider.width
            height: slider.height

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 6

                Text {
                    text: slider.icon
                    color: "#1C1C1E"
                    font.family: Vars.iconFontFamily
                    font.pixelSize: 11
                }
                Text {
                    text: slider.label
                    color: "#1C1C1E"
                    font.family: Vars.fontFamily
                    font.pixelSize: 11
                    font.weight: Vars.fontBoldWeight
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                Text {
                    text: slider.muted ? "Mute" : (Math.round(slider.displayedValue * 100) + "%")
                    color: "#3A3A3C"
                    font.family: Vars.fontFamily
                    font.pixelSize: 10
                    font.weight: Vars.fontBoldWeight
                    font.features: Vars.tabularFeatures
                }
            }
        }
    }

    MouseArea {
        id: trackMa
        anchors.fill: parent
        enabled: slider.enabled
        hoverEnabled: true
        preventStealing: true
        cursorShape: slider.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onPressed: (mouse) => slider.applyPointer(mouse.x)
        onPositionChanged: (mouse) => {
            if (pressed) slider.applyPointer(mouse.x)
        }
    }

    // Optional right-side mute click target over percentage readout
    MouseArea {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 38
        enabled: slider.showMuteAction && slider.enabled
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: slider.muteToggled()
    }
}
