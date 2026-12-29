import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell.Services.UPower

import "../../config"
import "../../services"

RowLayout {
    id: root
    spacing: 5

    property real fontSize: Vars.fontBase

    visible: PowerService.ready // no battery on this machine -> widget just isn't shown

    // Smoke-white macOS palette (no stark pure #FFFFFF)
    readonly property color textColor: "#ECECEC"
    readonly property color shellColor: Qt.rgba(0.847, 0.847, 0.847, 0.78) // muted #D8D8D8
    readonly property color cavityColor: Qt.rgba(0.0, 0.0, 0.0, 0.35)

    readonly property string modeKind: {
        if (PowerService.charging) return "charging"
        if (PowerService.profile === PowerProfile.PowerSaver) return "eco"
        if (PowerProfile.Performance === PowerService.profile) return "perf"
        return "balanced"
    }
    readonly property bool hasBadge: modeKind !== "balanced"

    readonly property color fillColor: {
        if (PowerService.critical && !PowerService.charging) return "#FF453A"
        switch (modeKind) {
        case "charging": return "#30D158" // refined macOS green
        case "eco":      return "#C4A855" // muted warm amber
        case "perf":     return "#C47848" // muted orange
        default:         return "#ECECEC" // smoke white
        }
    }

    readonly property color badgeColor: {
        switch (modeKind) {
        case "charging": return "#30D158"
        case "eco":      return "#C4A855"
        case "perf":     return "#F28C48" // pops clearly with hollow-core flame silhouette
        default:         return "transparent"
        }
    }

    // Minimal single-silhouette paths (24x24 normalized viewBox)
    // eco shifted slightly left inside the box so all 3 glyphs clear the fill bar edge equally.
    readonly property string badgePath: {
        switch (modeKind) {
        case "charging": return "M 13.8 1.2 L 4.6 13.4 H 11.4 L 9.6 22.8 L 19.4 10.4 H 12.6 Z"
        case "eco":      return "M 18.6 3.6 C 11.2 3.6 4.8 6.6 3.0 12.4 C 2.2 14.8 2.6 17.3 3.7 19.0 L 0.9 21.3 L 3.3 23.4 L 5.9 20.6 C 8.0 21.6 10.9 21.6 13.4 20.0 C 18.2 17.0 19.2 10.2 18.6 3.6 Z"
        case "perf":     return "M 11.8 1.0 C 12.4 4.2 14.6 6.2 15.4 9.2 C 16.0 8.4 16.2 7.4 16.1 6.4 C 17.8 8.8 18.6 11.8 18.2 14.8 C 17.8 19.2 14.8 22.4 11.0 22.4 C 7.2 22.4 4.2 19.2 4.2 15.0 C 4.2 11.6 6.4 8.6 7.4 6.2 C 7.9 7.8 8.6 8.9 9.2 9.4 C 9.1 6.2 10.4 3.4 11.8 1.0 Z M 11.1 19.6 C 13.0 19.6 14.4 18.2 14.3 16.2 C 14.2 14.4 12.6 13.2 11.1 11.4 C 9.7 13.2 8.1 14.5 8.1 16.4 C 8.1 18.2 9.3 19.6 11.1 19.6 Z"
        default:         return ""
        }
    }

    // Strict integer pixel-snapped geometry (2:1 macOS ratio, 1x DPI safe)
    // On bar (fontSize ~13.5): 24x12 body, 1px border, 1px gap, 20x8 cavity, 2x4 nub at +1px
    readonly property int battH: Math.max(8, Math.round(root.fontSize * 0.88))
    readonly property int battW: battH * 2
    readonly property int borderW: 1
    readonly property int innerGap: 1
    readonly property int inset: borderW + innerGap
    readonly property int cavityW: Math.max(2, battW - inset * 2)
    readonly property int cavityH: Math.max(2, battH - inset * 2)
    readonly property int outerRadius: battH >= 12 ? 3 : 2
    readonly property int innerRadius: 1

    readonly property real fillRatio: Math.max(0.0, Math.min(1.0, PowerService.level / 100.0))
    readonly property int fillW: PowerService.level <= 0
        ? 0
        : Math.max(2, Math.min(cavityW, Math.round(cavityW * fillRatio)))

    // Nub height shares parity with battH so (battH - nubH) / 2 is always an exact integer
    readonly property int nubGap: 1
    readonly property int nubW: 2
    readonly property int _rawNubH: Math.max(4, Math.round(battH * 0.36))
    readonly property int nubH: (_rawNubH % 2 === battH % 2) ? _rawNubH : Math.max(4, _rawNubH - 1)
    readonly property int nubY: Math.round((battH - nubH) / 2)

    // Left-edge overlapping badge (collapses to 0 when Balanced / no badge)
    readonly property int badgeSize: battH
    readonly property int overlap: Math.max(2, Math.round(badgeSize * 0.33)) // 4px on 12px bar so ink cleanly hugs border
    readonly property int badgeY: Math.round((battH - badgeSize) / 2)
    readonly property int shellX: hasBadge ? (badgeSize - overlap) : 0
    readonly property real cutoutLineWidth: 1.8 // ~0.9px tight contour halo strictly on outer border

    function traceBadge(ctx, kind) {
        ctx.beginPath()
        if (kind === "charging") {
            ctx.moveTo(13.8, 1.2)
            ctx.lineTo(4.6, 13.4)
            ctx.lineTo(11.4, 13.4)
            ctx.lineTo(9.6, 22.8)
            ctx.lineTo(19.4, 10.4)
            ctx.lineTo(12.6, 10.4)
            ctx.closePath()
        } else if (kind === "eco") {
            ctx.moveTo(18.6, 3.6)
            ctx.bezierCurveTo(11.2, 3.6, 4.8, 6.6, 3.0, 12.4)
            ctx.bezierCurveTo(2.2, 14.8, 2.6, 17.3, 3.7, 19.0)
            ctx.lineTo(0.9, 21.3)
            ctx.lineTo(3.3, 23.4)
            ctx.lineTo(5.9, 20.6)
            ctx.bezierCurveTo(8.0, 21.6, 10.9, 21.6, 13.4, 20.0)
            ctx.bezierCurveTo(18.2, 17.0, 19.2, 10.2, 18.6, 3.6)
            ctx.closePath()
        } else if (kind === "perf") {
            // Outer contour only for the border cutout (inner flame core stays transparent)
            ctx.moveTo(11.8, 1.0)
            ctx.bezierCurveTo(12.4, 4.2, 14.6, 6.2, 15.4, 9.2)
            ctx.bezierCurveTo(16.0, 8.4, 16.2, 7.4, 16.1, 6.4)
            ctx.bezierCurveTo(17.8, 8.8, 18.6, 11.8, 18.2, 14.8)
            ctx.bezierCurveTo(17.8, 19.2, 14.8, 22.4, 11.0, 22.4)
            ctx.bezierCurveTo(7.2, 22.4, 4.2, 19.2, 4.2, 15.0)
            ctx.bezierCurveTo(4.2, 11.6, 6.4, 8.6, 7.4, 6.2)
            ctx.bezierCurveTo(7.9, 7.8, 8.6, 8.9, 9.2, 9.4)
            ctx.bezierCurveTo(9.1, 6.2, 10.4, 3.4, 11.8, 1.0)
            ctx.closePath()
        }
    }

    Item {
        id: batteryIcon
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: root.shellX + root.battW + root.nubGap + root.nubW
        implicitHeight: root.battH

        // Balanced / no-badge mode: pure integer-snapped Rectangle primitives (zero Canvas/layer)
        Rectangle {
            visible: !root.hasBadge
            x: 0
            y: 0
            width: root.battW
            height: root.battH
            radius: root.outerRadius
            color: root.cavityColor
            border.color: root.shellColor
            border.width: root.borderW

            Rectangle {
                x: root.inset
                y: root.inset
                width: root.fillW
                height: root.cavityH
                radius: root.innerRadius
                color: root.fillColor
                visible: width > 0

                Behavior on width {
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
                Behavior on color {
                    ColorAnimation { duration: 160 }
                }
            }
        }

        // Badge modes: integer-aligned Canvas with REAL destination-out alpha cutout
        // Works seamlessly over translucent / light / colorful wallpapers with no dark halo box.
        Canvas {
            id: shellCanvas
            visible: root.hasBadge
            x: root.shellX
            y: 0
            width: root.battW
            height: root.battH
            renderStrategy: Canvas.Immediate
            antialiasing: true

            property string _kind: root.modeKind
            property int _fillW: root.fillW
            property color _fillColor: root.fillColor
            property int _battW: root.battW
            property int _battH: root.battH
            on_KindChanged: requestPaint()
            on_FillWChanged: requestPaint()
            on_FillColorChanged: requestPaint()
            on_BattWChanged: requestPaint()
            on_BattHChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()

            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()

                const w = root.battW
                const h = root.battH
                const rOuter = root.outerRadius - 0.5
                const inset = root.inset

                // 1. Translucent charcoal cavity
                ctx.fillStyle = root.cavityColor.toString()
                ctx.beginPath()
                ctx.roundedRect(0.5, 0.5, w - 1, h - 1, rOuter, rOuter)
                ctx.fill()

                // 2. Crisp 1px shell border
                ctx.strokeStyle = root.shellColor.toString()
                ctx.lineWidth = root.borderW
                ctx.beginPath()
                ctx.roundedRect(0.5, 0.5, w - 1, h - 1, rOuter, rOuter)
                ctx.stroke()

                // 3. True alpha cutout notch applied strictly to the outer border & cavity
                ctx.save()
                ctx.globalCompositeOperation = "destination-out"
                ctx.translate(-root.shellX, root.badgeY)
                const s = root.badgeSize / 24
                ctx.scale(s, s)
                root.traceBadge(ctx, root.modeKind)
                ctx.fillStyle = "#000000"
                ctx.fill()
                ctx.lineWidth = root.cutoutLineWidth / s
                ctx.lineJoin = "round"
                ctx.lineCap = "round"
                ctx.strokeStyle = "#000000"
                ctx.stroke()
                ctx.restore()

                // 4. Unmasked charge fill bar (drawn AFTER cutout so its left edge stays straight)
                if (root.fillW > 0) {
                    ctx.fillStyle = root.fillColor.toString()
                    ctx.beginPath()
                    ctx.roundedRect(inset, inset, root.fillW, root.cavityH, root.innerRadius, root.innerRadius)
                    ctx.fill()
                }
            }
        }

        // Integer-snapped right terminal cap (right corners rounded only, 1px gap)
        Rectangle {
            x: root.shellX + root.battW + root.nubGap
            y: root.nubY
            width: root.nubW
            height: root.nubH
            color: root.shellColor
            topLeftRadius: 0
            bottomLeftRadius: 0
            topRightRadius: 1
            bottomRightRadius: 1
        }

        // Crisp left-edge overlapping status badge (always keeps its mode color)
        Shape {
            id: badgeShape
            visible: root.hasBadge
            preferredRendererType: Shape.CurveRenderer
            antialiasing: true
            x: 0
            y: root.badgeY
            width: root.badgeSize
            height: root.badgeSize

            ShapePath {
                fillColor: root.badgeColor
                strokeColor: "transparent"
                fillRule: ShapePath.OddEvenFill
                scale: Qt.size(badgeShape.width / 24, badgeShape.height / 24)
                PathSvg { path: root.badgePath }
            }
        }
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: PowerService.level + "%"
        color: root.textColor
        font.family: Vars.fontFamily
        font.pixelSize: root.fontSize
        font.weight: Vars.fontBoldWeight
        font.features: Vars.tabularFeatures
        renderType: Text.QtRendering
    }
}
