import QtQuick

import "../../config"

// Reusable macOS Liquid Glass inner capsule/tile with subtle top-down specular sheen.
Rectangle {
    id: root

    property bool hovered: false
    property bool active: false
    property real sheenOpacity: 1.0
    property color baseColor: active
        ? Colors.menuSurfaceActiveBg
        : (hovered ? Colors.menuSurfaceHoverBg : Colors.menuSurfaceBg)
    property color rimColor: (active || hovered) ? Colors.menuInnerActiveBorder : Colors.menuInnerBorder

    color: baseColor
    border.color: rimColor
    border.width: 1

    Behavior on color { ColorAnimation { duration: 130 } }
    Behavior on border.color { ColorAnimation { duration: 130 } }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(1, parent.radius - 1)
        opacity: root.sheenOpacity
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.active ? Qt.rgba(1, 1, 1, 0.16) : Colors.menuSheenTop }
            GradientStop { position: 0.38; color: Colors.menuSheenMid }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}
