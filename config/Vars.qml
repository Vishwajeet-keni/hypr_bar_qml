pragma Singleton
import QtQuick

QtObject {
    // ── Single source of truth ──
    readonly property int barHeight: 26
    readonly property int battery_low: 20
    readonly property int barTopMargin: 3
    readonly property int barSideMargin: 8

    // ── Typography presets ──
    // Switch fontPreset between: "google-sans" | "sf-pro" | "jetbrains"
    // "sf-pro" requires SF Pro Text installed locally (otherwise fontconfig falls back).
    readonly property string fontPreset: "sf-pro"

    readonly property var fontPresets: ({
        "google-sans": {
            family: "Google Sans Flex",
            monoFamily: "JetBrainsMono Nerd Font",
            weight: Font.Normal,
            boldWeight: Font.Medium,
            tabularFeatures: ({ "tnum": 1 })
        },
        "sf-pro": {
            family: "SF Pro Text",
            monoFamily: "JetBrainsMono Nerd Font",
            weight: Font.Normal,
            boldWeight: Font.Medium,
            tabularFeatures: ({ "tnum": 1 })
        },
        "jetbrains": {
            family: "JetBrainsMono Nerd Font",
            monoFamily: "JetBrainsMono Nerd Font",
            weight: Font.Normal,
            boldWeight: Font.Bold,
            tabularFeatures: ({})
        }
    })

    readonly property var _activeFont: fontPresets[fontPreset] || fontPresets["jetbrains"]

    // Derived sizes — mirrors variables.scss's own comment: don't edit
    // these directly, edit barHeight and these follow.
    // iconFontFamily uses ~/.config/fontconfig/conf.d/99-tabler-icons.conf to give each
    // ttf-tabler-icons weight a unique family name (upstream ships all 4 as "tabler-icons").
    // Options: "Tabler Icons" (2px) | "Tabler Icons 300" (1.5px) | "Tabler Icons 200" (1px) | "Tabler Icons Filled"
    readonly property string fontFamily: _activeFont.family
    readonly property string monoFontFamily: _activeFont.monoFamily
    readonly property string iconFontFamily: "Tabler Icons"
    readonly property int fontWeight: _activeFont.weight
    readonly property int fontBoldWeight: _activeFont.boldWeight
    readonly property var tabularFeatures: _activeFont.tabularFeatures
    readonly property real fontLogo: barHeight * 0.714
    readonly property real fontBase: barHeight * 0.518
    readonly property real fontSm: barHeight * 0.429
    readonly property real btnSize: barHeight * 0.714

    // Derived spacing/padding
    readonly property real padEdge: barHeight * 0.286
    readonly property real padLogoH: barHeight * 0.071
    readonly property real padWsBtn: barHeight * 0.036
    readonly property real padTipV: barHeight * 0.214
    readonly property real padTipH: barHeight * 0.357

}