pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

import "../config"
import "../assets"

Item {
    id: root

    readonly property var battery: UPower.displayDevice
    readonly property var profile: PowerProfiles.profile
    readonly property bool ready: battery.ready && battery.isPresent
    readonly property int level: Math.round(battery.percentage * 100)
    readonly property bool charging: battery.state === UPowerDeviceState.Charging
        || battery.state === UPowerDeviceState.PendingCharge
    readonly property bool critical: ready && level <= Vars.battery_low
    readonly property bool shouldWarn: critical && battery.state === UPowerDeviceState.Discharging
    readonly property string profileString: PowerProfile.toString(profile)
    readonly property bool busy: profileProc.running
    property string lastError: ""
    property bool _restoreAttempted: false

    readonly property string currentProfileArg: {
        switch (profile) {
        case PowerProfile.PowerSaver:  return "power-saver"
        case PowerProfile.Performance: return "performance"
        default:                       return "balanced"
        }
    }

    onShouldWarnChanged: {
        if (shouldWarn && !AppState.lowBattShown) {
            AppState.lowBattVisible = true
            AppState.lowBattShown = true
        } else if (!shouldWarn) {
            AppState.lowBattShown = false
        }
    }

    readonly property string batteryLvlIcon: {
        if (level >= 90) return Icons.battery.lvl[4]
        if (level >= 60) return Icons.battery.lvl[3]
        if (level >= 40) return Icons.battery.lvl[2]
        if (level >= 10) return Icons.battery.lvl[1]
        return Icons.battery.lvl[0]
    }

    readonly property string batteryIcon: {
        if (charging) return Icons.battery.Charging + batteryLvlIcon
        if (profile !== PowerProfile.Balanced) {
            return Icons.battery[profileString] + batteryLvlIcon
        }
        return batteryLvlIcon
    }

    readonly property color batteryColor: Colors.batteryColor(critical, charging, profileString)

    readonly property string profileLabel: {
        switch (profile) {
        case PowerProfile.PowerSaver:  return "Saver"
        case PowerProfile.Performance: return "Perf"
        default:                       return "Bal"
        }
    }

    function applyProfile(arg, persist) {
        if (profileProc.running || !arg) return
        lastError = ""
        profileProc.pendingArg = arg
        profileProc.persistOnSuccess = !!persist
        profileProc.exec(["tlpctl", "set", arg])
    }

    function restoreState() {
        if (_restoreAttempted || !PersistService.ready) return
        const saved = PersistService.getValue("powerProfile")
        if (saved !== "power-saver" && saved !== "balanced" && saved !== "performance") {
            _restoreAttempted = true
            return
        }
        if (saved === currentProfileArg) {
            _restoreAttempted = true
            return
        }
        if (profileProc.running) return
        _restoreAttempted = true
        applyProfile(saved, false)
    }

    function cycleProfile() {
        if (profileProc.running) return
        let nextArg = "balanced"
        if (profile === PowerProfile.PowerSaver) {
            nextArg = "balanced"
        } else if (profile === PowerProfile.Balanced) {
            nextArg = "performance"
        } else {
            nextArg = "power-saver"
        }
        applyProfile(nextArg, true)
    }

    function lockScreen() {
        AppState.closeAllMenus()
        Quickshell.execDetached(["hyprlock"])
    }

    Process {
        id: profileProc
        property string pendingArg: ""
        property bool persistOnSuccess: false
        stderr: StdioCollector {
            onStreamFinished: {
                const err = this.text.trim()
                if (err) {
                    root.lastError = err
                    console.warn("PowerService tlpctl:", err)
                }
            }
        }
        onExited: (exitCode) => {
            if (exitCode === 0 && persistOnSuccess && pendingArg) {
                PersistService.setValue("powerProfile", pendingArg)
            }
            persistOnSuccess = false
            pendingArg = ""
        }
    }

    Connections {
        target: PersistService
        function onStateLoaded() {
            restoreDelayTimer.restart()
        }
    }

    // Small settle delay so PowerProfiles/UPower finishes reading the initial profile before comparing
    Timer {
        id: restoreDelayTimer
        interval: 300
        repeat: false
        onTriggered: root.restoreState()
    }

    Component.onCompleted: {
        if (PersistService.ready) {
            restoreDelayTimer.restart()
        }
    }
}
