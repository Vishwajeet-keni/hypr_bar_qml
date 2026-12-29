pragma Singleton
import QtQuick

QtObject {

    // Main Logo Colour
    readonly property color archlinux_color: "#1793d1"


    // Theme
    // readonly property color barBg: Qt.rgba(0, 0, 0, 0.5)
    readonly property color barBg: Qt.rgba(0, 0, 0, 0)          // Alternative Look

    // readonly property color barBorder: "whitesmoke"
    readonly property color barBorder: Qt.rgba(0, 0, 0, 0)      // Alternative Look

    // Glass look
    readonly property color glassBg: Qt.rgba(1, 1, 1, 0.08)
    readonly property color glassBorder: Qt.rgba(1, 1, 1, 0.18)

    // Unified Liquid Glass palette (tuned for HyprGlass contour refraction)
    readonly property color menuGlassBg: Qt.rgba(0.06, 0.07, 0.10, 0.30)
    readonly property color menuSurfaceBg: Qt.rgba(1, 1, 1, 0.08)
    readonly property color menuSurfaceHoverBg: Qt.rgba(1, 1, 1, 0.15)
    readonly property color menuSurfaceActiveBg: Qt.rgba(1, 1, 1, 0.21)
    readonly property color menuPillBg: Qt.rgba(1, 1, 1, 0.12)
    readonly property color menuBorder: Qt.rgba(1, 1, 1, 0.24)
    readonly property color menuBorderTop: Qt.rgba(1, 1, 1, 0.42)
    readonly property color menuBorderBottom: Qt.rgba(1, 1, 1, 0.08)
    readonly property color menuInnerBorder: Qt.rgba(1, 1, 1, 0.16)
    readonly property color menuInnerActiveBorder: Qt.rgba(1, 1, 1, 0.38)
    readonly property color menuSheenTop: Qt.rgba(1, 1, 1, 0.14)
    readonly property color menuSheenMid: Qt.rgba(1, 1, 1, 0.03)
    readonly property color menuTextPrimary: "#F5F5F7"
    readonly property color menuTextMuted: "#B8BBC2"
    readonly property color menuTextTertiary: "#7D808A"
    readonly property color macBlue: "#0A84FF"
    readonly property color macBlueHover: "#409CFF"
    readonly property color macGreen: "#30D158"
    readonly property color macRed: "#FF453A"

    // ── Catppuccin Mocha palette ──
    readonly property color accentMauve: "#cba6f7"
    readonly property color accentBlue: "#1793d1"
    readonly property color textPrimary: "whitesmoke"
    readonly property color textMuted: Qt.rgba(0.804, 0.839, 0.957, 0.55)
    readonly property color bgDark: "#11111b"
    readonly property color danger: "#FF453A"
    readonly property color success: "#30D158"
    readonly property color warning: "#FFD60A"

    // Battery Colour theme
    readonly property color batteryCritical: "#D9534F" // muted brick red

    function batteryColor(critical, charging, powerProfile) {
        if (critical) return batteryCritical  // overrides everything else
        if (charging) return "#7FB069"        // soft sage green

        switch (powerProfile) {
        case "PowerSaver":  return "#C4A855"  // muted gold
        case "Performance": return "#C47848"  // muted terracotta
        default:            return Colors.textPrimary
        }
    }
    
    function systemStateColor(state) {
        switch (state) {
            
            case "cpu-idle":        return "#74c7ec"
            case "cpu-low":         return "#89b4fa"
            case "cpu-moderate":    return "#89dceb"
            case "cpu-high":        return "#74c7ec"
            case "cpu-critical":    return "#f38ba8"

            case "mem-normal":      return "#cba6f7"
            case "mem-moderate":    return "#b4befe"
            case "mem-high":        return "#cba6f7"
            case "mem-critical":    return "#f5c2e7"

            case "temp-cool":       return "#89dceb"
            case "temp-normal":     return "#a6e3a1"
            case "temp-warm":       return "#f9e2af"
            case "temp-hot":        return "#fab387"
            case "temp-crit":       return "#f38ba8"

            default: return textPrimary
        }
    }
}