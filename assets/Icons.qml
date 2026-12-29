pragma Singleton
import QtQuick

QtObject {
    // Codepoints verified against /usr/share/fonts/TTF/tabler-icons.ttf (ttf-tabler-icons 3.50.0)

    // Updates
    readonly property string updates: "\u{eb13}"          // refresh

    // Menu
    readonly property string menu: "\u{f026}"             // menu-2
    readonly property string settings: "\u{eb20}"         // settings
    readonly property string lock: "\u{eae2}"             // lock
    readonly property string power: "\u{eb0d}"            // power
    readonly property string reboot: "\u{eb15}"           // rotate-clockwise
    readonly property string logout: "\u{eba8}"           // logout
    readonly property string suspend: "\u{eaf8}"          // moon
    readonly property string hibernate: "\u{ec0b}"        // snowflake

    readonly property string wifi: "\u{eb52}"             // wifi
    readonly property string wifiOff: "\u{ecfa}"          // wifi-off
    readonly property string bluetooth: "\u{ea37}"        // bluetooth
    readonly property string bluetoothOff: "\u{eceb}"     // bluetooth-off
    readonly property string hotspot: "\u{ed1b}"          // access-point

    readonly property string play: "\u{ed46}"             // player-play
    readonly property string pause: "\u{ed45}"            // player-pause
    readonly property string prevTrack: "\u{ed48}"        // player-skip-back
    readonly property string nextTrack: "\u{ed49}"        // player-skip-forward
    readonly property string music: "\u{eafc}"            // music
    readonly property string brightness: "\u{eb30}"       // sun
    readonly property string volume: "\u{eb51}"           // volume
    readonly property string volumeLow: "\u{eb4f}"        // volume-2
    readonly property string volumeMuted: "\u{f1c3}"      // volume-off
    readonly property string check: "\u{ea5e}"            // check
    readonly property string close: "\u{eb55}"            // x
    readonly property string refresh: "\u{eb13}"          // refresh
    readonly property string trash: "\u{eb41}"            // trash
    readonly property string eye: "\u{ea9a}"              // eye
    readonly property string eyeOff: "\u{ecf0}"           // eye-off

    // Battery Icons
    readonly property var battery: {
        "lvl": {
            0: "\u{ea34}", // battery
            1: "\u{ea2f}", // battery-1
            2: "\u{ea30}", // battery-2
            3: "\u{ea31}", // battery-3
            4: "\u{ea32}"  // battery-4
        },
        "Charging": "\u{ea33}",    // battery-charging
        "PowerSaver": "\u{ef3c}",  // battery-eco
        "Performance": "\u{ffbd}"  // battery-spark
    }

    // System Stats Icons
    readonly property var system_stats: {
        "cpu": "\u{ef8e}",    // cpu
        "mem": "\u{102b7}",   // memory
        "temp": {
            "temp-cool":   "\u{fda3}", // temperature-snow
            "temp-normal": "\u{ebed}", // temperature-minus
            "temp-warm":   "\u{eb38}", // temperature
            "temp-hot":    "\u{ebee}", // temperature-plus
            "temp-crit":   "\u{fda4}"  // temperature-sun
        }
    }

    function tempIcon(state) { return system_stats.temp[state] || system_stats.temp["temp-cool"] }
}