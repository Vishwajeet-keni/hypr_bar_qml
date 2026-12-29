pragma Singleton
import QtQuick
import Quickshell.Io

import "../config"

Item {
    id: root

    property bool powered: false
    property bool busy: actionProc.running
    property bool scanning: scanProc.running
    property var devices: []
    property string activeDeviceMac: ""
    property string lastError: ""
    property bool _initialStatusDone: false
    property bool _restoreAttempted: false

    function tryRestoreState() {
        if (_restoreAttempted || !PersistService.ready || !_initialStatusDone) return
        const savedPowered = PersistService.getValue("bluetoothPowered")
        if (typeof savedPowered !== "boolean" || savedPowered === powered) {
            _restoreAttempted = true
            return
        }
        if (actionProc.running) return
        _restoreAttempted = true
        actionProc.persistOnSuccess = false
        actionProc.exec(["bluetoothctl", "power", savedPowered ? "on" : "off"])
    }

    function refreshState() {
        if (!statusProc.running) {
            statusProc.running = true
        }
    }

    function togglePower() {
        if (actionProc.running) return
        lastError = ""
        activeDeviceMac = ""
        const targetPowered = !powered
        actionProc.pendingPowered = targetPowered
        actionProc.persistOnSuccess = true
        actionProc.exec(["bluetoothctl", "power", targetPowered ? "on" : "off"])
    }

    function startScan() {
        if (!powered || scanProc.running) return
        lastError = ""
        scanProc.exec(["bluetoothctl", "--timeout", "8", "scan", "on"])
    }

    function stopScan() {
        if (scanProc.running) {
            scanProc.signal(15)
        }
    }

    function connectDevice(mac) {
        if (actionProc.running || !mac) return
        lastError = ""
        activeDeviceMac = mac
        actionProc.exec(["bluetoothctl", "connect", mac])
    }

    function disconnectDevice(mac) {
        if (actionProc.running || !mac) return
        lastError = ""
        activeDeviceMac = mac
        actionProc.exec(["bluetoothctl", "disconnect", mac])
    }

    function pairAndConnect(mac) {
        if (actionProc.running || !mac) return
        lastError = ""
        activeDeviceMac = mac
        actionProc.exec([
            "bash", "-c",
            "bluetoothctl --timeout 15 pair \"$1\" && bluetoothctl trust \"$1\" && bluetoothctl connect \"$1\"",
            "_", mac
        ])
    }

    function removeDevice(mac) {
        if (actionProc.running || !mac) return
        lastError = ""
        activeDeviceMac = mac
        actionProc.exec(["bluetoothctl", "remove", mac])
    }

    function parseDeviceLine(line) {
        const m = /^Device\s+([0-9A-Fa-f:]{17})\s*(.*)$/.exec(line.trim())
        if (!m) return null
        return { mac: m[1].toUpperCase(), name: (m[2] || m[1]).trim() }
    }

    Process {
        id: statusProc
        command: [
            "bash", "-c",
            "bluetoothctl show 2>/dev/null | grep -E 'Powered:|Discovering:' || true\n" +
            "echo '===ALL==='\n" +
            "bluetoothctl devices 2>/dev/null || true\n" +
            "echo '===PAIRED==='\n" +
            "bluetoothctl devices Paired 2>/dev/null || true\n" +
            "echo '===CONNECTED==='\n" +
            "bluetoothctl devices Connected 2>/dev/null || true\n" +
            "echo '===TRUSTED==='\n" +
            "bluetoothctl devices Trusted 2>/dev/null || true"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")
                let section = "SHOW"
                let nextPowered = false
                const allMap = {}
                const pairedSet = {}
                const connectedSet = {}
                const trustedSet = {}

                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim()
                    if (!line) continue
                    if (line === "===ALL===") { section = "ALL"; continue }
                    if (line === "===PAIRED===") { section = "PAIRED"; continue }
                    if (line === "===CONNECTED===") { section = "CONNECTED"; continue }
                    if (line === "===TRUSTED===") { section = "TRUSTED"; continue }

                    if (section === "SHOW") {
                        if (line.indexOf("Powered: yes") !== -1) nextPowered = true
                        continue
                    }

                    const parsed = root.parseDeviceLine(line)
                    if (!parsed) continue

                    if (section === "ALL") {
                        allMap[parsed.mac] = parsed.name
                    } else if (section === "PAIRED") {
                        pairedSet[parsed.mac] = true
                    } else if (section === "CONNECTED") {
                        connectedSet[parsed.mac] = true
                    } else if (section === "TRUSTED") {
                        trustedSet[parsed.mac] = true
                    }
                }

                root.powered = nextPowered
                const list = Object.keys(allMap).map(mac => ({
                    mac: mac,
                    name: allMap[mac],
                    connected: !!connectedSet[mac],
                    paired: !!pairedSet[mac],
                    trusted: !!trustedSet[mac]
                }))
                list.sort((a, b) => {
                    if (a.connected !== b.connected) return a.connected ? -1 : 1
                    if (a.paired !== b.paired) return a.paired ? -1 : 1
                    return a.name.localeCompare(b.name)
                })
                root.devices = list
                root._initialStatusDone = true
                root.tryRestoreState()
            }
        }
    }

    Process {
        id: scanProc
        stderr: StdioCollector {
            onStreamFinished: {
                const err = this.text.trim()
                if (err) root.lastError = err
            }
        }
        onExited: root.refreshState()
    }

    Process {
        id: actionProc
        property bool persistOnSuccess: false
        property bool pendingPowered: false
        stderr: StdioCollector {
            onStreamFinished: {
                const err = this.text.trim()
                if (err) root.lastError = err
            }
        }
        onExited: (exitCode) => {
            if (exitCode === 0 && persistOnSuccess) {
                PersistService.setValue("bluetoothPowered", pendingPowered)
            }
            persistOnSuccess = false
            root.activeDeviceMac = ""
            root.refreshState()
        }
    }

    Timer {
        interval: 2000
        running: AppState.bluetoothPopupOpen && root.scanning
        repeat: true
        onTriggered: root.refreshState()
    }

    Timer {
        interval: AppState.anyMenuOpen ? 5000 : 20000
        running: true
        repeat: true
        onTriggered: root.refreshState()
    }

    Connections {
        target: PersistService
        function onStateLoaded() {
            root.tryRestoreState()
        }
    }

    Connections {
        target: AppState
        function onActiveMenuPopupChanged() {
            if (AppState.anyMenuOpen) {
                root.refreshState()
            }
            if (AppState.bluetoothPopupOpen && root.powered) {
                root.startScan()
            } else if (!AppState.bluetoothPopupOpen && root.scanning) {
                root.stopScan()
            }
        }
    }

    Component.onCompleted: refreshState()
}
