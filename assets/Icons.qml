pragma Singleton
import QtQuick

QtObject{
    // Updates
    readonly property string updates: "\u{f021}"

    // Menu
    readonly property string menu: "\u{F07E1}"
    readonly property string settings: "\u{f013}"
    readonly property string lock: "\u{f023}"
    readonly property string power: "\u{f011}"
    readonly property string reboot: "\u{f021}"
    readonly property string logout: "\u{f08b}"
    readonly property string suspend: "\u{f186}"
    readonly property string hibernate: "\u{f2dc}"

    readonly property string wifi: "\u{f1eb}"
    readonly property string wifiOff: "\u{f05aa}"
    readonly property string bluetooth: "\u{f294}"
    readonly property string bluetoothOff: "\u{f00b2}"
    readonly property string hotspot: "\u{f0318}"

    readonly property string play: "\u{f04b}"
    readonly property string pause: "\u{f04c}"
    readonly property string prevTrack: "\u{f048}"
    readonly property string nextTrack: "\u{f051}"
    readonly property string music: "\u{f001}"
    readonly property string brightness: "\u{f185}"
    readonly property string volume: "\u{f028}"
    readonly property string volumeLow: "\u{f027}"
    readonly property string volumeMuted: "\u{f026}"
    readonly property string check: "\u{f00c}"
    readonly property string close: "\u{f00d}"
    readonly property string refresh: "\u{f021}"
    readonly property string trash: "\u{f1f8}"
    readonly property string eye: "\u{f06e}"
    readonly property string eyeOff: "\u{f070}"


    // Battery Icons
    readonly property var battery: {
        "lvl":{0:"\u{f244}", 1:"\u{f243}", 2:"\u{f242}", 3:"\u{f241}", 4:"\u{f240}"}, 
        "Charging":"\u{f0e7}", "PowerSaver":"\u{f06c}", "Performance":"\u{f0e4}"
    }

    // System Stats Icons
    readonly property var system_stats: {"cpu":"\u{f4bc}", "mem":"\u{f0a0}", 
                                         "temp":{"temp-cool"  :"\u{f2cb}",
                                                 "temp-normal":"\u{f2ca}",
                                                 "temp-warm"  :"\u{f2c9}",
                                                 "temp-hot"   :"\u{f2c8}",
                                                 "temp-crit"  :"\u{f2c7}"}}

    function tempIcon(state) {return system_stats.temp[state] || system_stats.temp["temp-cool"]}
}