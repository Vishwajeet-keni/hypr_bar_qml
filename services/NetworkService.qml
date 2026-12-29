pragma Singleton
import QtQuick
import Quickshell.Io

import "../config"

Item {
    id: root

    property bool wifiEnabled: false
    property bool wifiBusy: wifiActionProc.running
    property bool scanning: scanProc.running
    property string wifiIfname: ""
    property string connectedSsid: ""
    property var networks: []
    property var savedSsids: ({})
    property string wifiError: ""

    property bool hotspotActive: false
    property bool hotspotBusy: hotspotProc.running
    property string hotspotConName: "HyprHotspot"
    property string hotspotSsid: "HyprHotspot"
    property string hotspotPassword: ""
    property string hotspotBand: "bg"
    property string hotspotError: ""

    property bool _initialStatusDone: false
    property bool _wifiRestoreAttempted: false
    property bool _hotspotRestoreAttempted: false
    property int _statusPollCount: 0

    function splitNmcliTerse(line) {
        const fields = []
        let cur = ""
        let escaped = false
        for (let i = 0; i < line.length; i++) {
            const ch = line[i]
            if (escaped) {
                cur += ch
                escaped = false
            } else if (ch === "\\") {
                escaped = true
            } else if (ch === ":") {
                fields.push(cur)
                cur = ""
            } else {
                cur += ch
            }
        }
        fields.push(cur)
        return fields
    }

    function refreshState() {
        if (!statusProc.running) {
            statusProc.running = true
        }
    }

    function refreshHotspotCreds() {
        if (!hotspotCredsProc.running) {
            hotspotCredsProc.running = true
        }
    }

    function scanWifi(rescan) {
        if (!wifiEnabled) {
            networks = []
            return
        }
        if (scanProc.running) return
        wifiError = ""
        scanProc.exec([
            "nmcli", "-t", "-f", "IN-USE,SSID,BSSID,SIGNAL,SECURITY",
            "device", "wifi", "list", "--rescan", rescan ? "yes" : "no"
        ])
    }

    function toggleWifi() {
        if (wifiActionProc.running) return
        wifiError = ""
        const targetEnabled = !wifiEnabled
        wifiActionProc.pendingScanAfter = targetEnabled
        wifiActionProc.pendingWifiEnabled = targetEnabled
        wifiActionProc.persistOnSuccess = true
        wifiActionProc.exec(["nmcli", "radio", "wifi", targetEnabled ? "on" : "off"])
    }

    function connectWifi(ssid, password) {
        if (wifiActionProc.running || !ssid) return
        wifiError = ""
        wifiActionProc.pendingScanAfter = true
        if (password && password.length > 0) {
            wifiActionProc.exec(["nmcli", "device", "wifi", "connect", ssid, "password", password])
        } else if (savedSsids[ssid]) {
            wifiActionProc.exec(["nmcli", "connection", "up", "id", ssid])
        } else {
            wifiActionProc.exec(["nmcli", "device", "wifi", "connect", ssid])
        }
    }

    function disconnectWifi(ssid) {
        if (wifiActionProc.running || !ssid) return
        wifiError = ""
        wifiActionProc.pendingScanAfter = true
        wifiActionProc.exec(["nmcli", "connection", "down", "id", ssid])
    }

    function forgetWifi(ssid) {
        if (wifiActionProc.running || !ssid) return
        wifiError = ""
        wifiActionProc.pendingScanAfter = true
        wifiActionProc.exec(["nmcli", "connection", "delete", "id", ssid])
    }

    function tryRestoreState() {
        if (!PersistService.ready || !_initialStatusDone) return

        // Restore saved hotspot band (non-secret) before attempting to bring hotspot up
        const savedBand = PersistService.getValue("hotspotBand")
        if ((savedBand === "bg" || savedBand === "a") && !hotspotActive && !hotspotBusy) {
            hotspotBand = savedBand
        }

        // 1. Restore Wi-Fi radio first (hotspot depends on Wi-Fi radio being on)
        if (!_wifiRestoreAttempted) {
            const savedWifi = PersistService.getValue("wifiEnabled")
            if (typeof savedWifi !== "boolean" || savedWifi === wifiEnabled) {
                _wifiRestoreAttempted = true
            } else {
                if (wifiActionProc.running) return
                _wifiRestoreAttempted = true
                wifiActionProc.pendingScanAfter = savedWifi
                wifiActionProc.persistOnSuccess = false
                wifiActionProc.exec(["nmcli", "radio", "wifi", savedWifi ? "on" : "off"])
                return
            }
        }

        // 2. Restore Hotspot state once Wi-Fi radio matches target
        if (!_hotspotRestoreAttempted) {
            const savedHotspot = PersistService.getValue("hotspotActive")
            if (typeof savedHotspot !== "boolean" || savedHotspot === hotspotActive) {
                _hotspotRestoreAttempted = true
                return
            }
            if (savedHotspot && !wifiEnabled) {
                // Saved Wi-Fi is off, so cannot start hotspot
                _hotspotRestoreAttempted = true
                return
            }
            // Give NetworkManager a couple polls to finish exposing wifiIfname at login
            if (savedHotspot && !wifiIfname && _statusPollCount < 4) return
            if (hotspotProc.running) return

            _hotspotRestoreAttempted = true
            hotspotProc.persistOnSuccess = false
            hotspotProc.pendingHotspotActive = savedHotspot
            if (savedHotspot) {
                // Reuse NetworkManager's saved HyprHotspot profile so credentials stay out of state.json
                hotspotProc.exec(["nmcli", "connection", "up", "id", hotspotConName])
            } else {
                hotspotProc.exec(["nmcli", "connection", "down", "id", hotspotConName])
            }
        }
    }

    function toggleHotspot() {
        if (hotspotProc.running) return
        hotspotError = ""
        if (hotspotActive) {
            hotspotProc.pendingHotspotActive = false
            hotspotProc.pendingBand = hotspotBand
            hotspotProc.persistOnSuccess = true
            hotspotProc.exec(["nmcli", "connection", "down", "id", hotspotConName])
            return
        }
        const ssid = hotspotSsid.trim()
        if (!ssid) {
            hotspotError = "SSID cannot be empty"
            return
        }
        if (hotspotPassword.length > 0 && hotspotPassword.length < 8) {
            hotspotError = "Password must be >= 8 chars or empty"
            return
        }
        const args = ["nmcli", "device", "wifi", "hotspot"]
        if (wifiIfname) {
            args.push("ifname", wifiIfname)
        }
        args.push("con-name", "HyprHotspot", "ssid", ssid, "band", hotspotBand)
        if (hotspotPassword.length >= 8) {
            args.push("password", hotspotPassword)
        }
        hotspotProc.pendingHotspotActive = true
        hotspotProc.pendingBand = hotspotBand
        hotspotProc.persistOnSuccess = true
        hotspotProc.exec(args)
    }

    Process {
        id: statusProc
        command: [
            "bash", "-c",
            "echo \"RADIO:$(nmcli radio wifi 2>/dev/null)\"\n" +
            "echo \"DEV:$(nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device 2>/dev/null | grep ':wifi:' | head -n1)\"\n" +
            "echo 'SAVED_START'\n" +
            "nmcli -t -f NAME,TYPE connection show 2>/dev/null | grep ':802-11-wireless$' || true\n" +
            "echo 'SAVED_END'\n" +
            "hotspot_con=''\n" +
            "for uuid in $(nmcli -t -f UUID,TYPE connection show --active 2>/dev/null | awk -F: '$2==\"802-11-wireless\"{print $1}'); do\n" +
            "  mode=$(nmcli -g 802-11-wireless.mode connection show uuid \"$uuid\" 2>/dev/null)\n" +
            "  if [ \"$mode\" = 'ap' ]; then\n" +
            "    hotspot_con=$(nmcli -g connection.id connection show uuid \"$uuid\" 2>/dev/null)\n" +
            "  fi\n" +
            "done\n" +
            "echo \"HOTSPOT:$hotspot_con\""
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")
                let inSaved = false
                const nextSaved = {}
                let nextHotspotActive = false
                let nextHotspotCon = "HyprHotspot"

                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].replace(/\s+$/, "")
                    if (line === "SAVED_START") { inSaved = true; continue }
                    if (line === "SAVED_END") { inSaved = false; continue }

                    if (inSaved) {
                        const parts = root.splitNmcliTerse(line)
                        if (parts.length >= 2 && parts[0]) {
                            nextSaved[parts[0]] = true
                        }
                        continue
                    }

                    if (line.startsWith("RADIO:")) {
                        root.wifiEnabled = (line.slice(6).trim() === "enabled")
                    } else if (line.startsWith("DEV:")) {
                        const devParts = root.splitNmcliTerse(line.slice(4))
                        root.wifiIfname = devParts[0] || ""
                        const devState = devParts[2] || ""
                        const connName = devParts[3] || ""
                        root.connectedSsid = (devState === "connected" && connName !== "HyprHotspot") ? connName : ""
                    } else if (line.startsWith("HOTSPOT:")) {
                        const hName = line.slice(8).trim()
                        if (hName) {
                            nextHotspotActive = true
                            nextHotspotCon = hName
                        }
                    }
                }

                root.savedSsids = nextSaved
                root.hotspotActive = nextHotspotActive
                root.hotspotConName = nextHotspotCon
                if (!root.wifiEnabled) {
                    root.networks = []
                    root.connectedSsid = ""
                }
                root._statusPollCount++
                root._initialStatusDone = true
                root.tryRestoreState()
            }
        }
    }

    Process {
        id: hotspotCredsProc
        command: [
            "bash", "-c",
            "echo \"HS_SSID:$(nmcli -s -g 802-11-wireless.ssid connection show HyprHotspot 2>/dev/null || true)\"\n" +
            "echo \"HS_PSK:$(nmcli -s -g 802-11-wireless-security.psk connection show HyprHotspot 2>/dev/null || true)\""
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].replace(/\s+$/, "")
                    if (line.startsWith("HS_SSID:")) {
                        const savedSsid = line.slice(8).trim()
                        if (savedSsid && !root.hotspotBusy && root.hotspotSsid === "HyprHotspot") {
                            root.hotspotSsid = savedSsid
                        }
                    } else if (line.startsWith("HS_PSK:")) {
                        const savedPsk = line.slice(7).trim()
                        if (savedPsk && !root.hotspotBusy && root.hotspotPassword === "") {
                            root.hotspotPassword = savedPsk
                        }
                    }
                }
            }
        }
    }

    Process {
        id: scanProc
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")
                const bySsid = {}
                for (let i = 0; i < lines.length; i++) {
                    const raw = lines[i].trim()
                    if (!raw) continue
                    const f = root.splitNmcliTerse(raw)
                    if (f.length < 4) continue
                    const active = (f[0].trim() === "*")
                    const ssid = f[1].trim()
                    if (!ssid) continue
                    const bssid = f[2] || ""
                    const signal = parseInt(f[3], 10) || 0
                    const security = (f[4] || "").trim()

                    if (active) {
                        root.connectedSsid = ssid
                    }

                    const existing = bySsid[ssid]
                    if (!existing || active || (!existing.active && signal > existing.signal)) {
                        bySsid[ssid] = {
                            ssid: ssid,
                            bssid: bssid,
                            signal: signal,
                            security: security,
                            active: active,
                            saved: !!root.savedSsids[ssid]
                        }
                    }
                }

                const list = Object.keys(bySsid).map(k => bySsid[k])
                list.sort((a, b) => {
                    if (a.active !== b.active) return a.active ? -1 : 1
                    if (a.saved !== b.saved) return a.saved ? -1 : 1
                    return b.signal - a.signal
                })
                root.networks = list
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                const err = this.text.trim()
                if (err) root.wifiError = err
            }
        }
    }

    Process {
        id: wifiActionProc
        property bool pendingScanAfter: false
        property bool persistOnSuccess: false
        property bool pendingWifiEnabled: false
        stderr: StdioCollector {
            onStreamFinished: {
                const err = this.text.trim()
                if (err) root.wifiError = err
            }
        }
        onExited: (exitCode) => {
            if (exitCode === 0 && persistOnSuccess) {
                if (!pendingWifiEnabled) {
                    // Turning Wi-Fi off also tears down any active hotspot
                    PersistService.setValues({ wifiEnabled: false, hotspotActive: false })
                } else {
                    PersistService.setValue("wifiEnabled", true)
                }
            }
            persistOnSuccess = false
            root.refreshState()
            if (exitCode === 0 && pendingScanAfter) {
                scanDelayTimer.restart()
            }
        }
    }

    Process {
        id: hotspotProc
        property bool persistOnSuccess: false
        property bool pendingHotspotActive: false
        property string pendingBand: "bg"
        stderr: StdioCollector {
            onStreamFinished: {
                const err = this.text.trim()
                if (err) root.hotspotError = err
            }
        }
        onExited: (exitCode) => {
            if (exitCode === 0 && persistOnSuccess) {
                if (pendingHotspotActive) {
                    PersistService.setValues({
                        wifiEnabled: true,
                        hotspotActive: true,
                        hotspotBand: pendingBand
                    })
                } else {
                    PersistService.setValue("hotspotActive", false)
                }
            }
            persistOnSuccess = false
            root.refreshState()
        }
    }

    Timer {
        id: scanDelayTimer
        interval: 900
        repeat: false
        onTriggered: root.scanWifi(false)
    }

    Timer {
        interval: AppState.anyMenuOpen ? 5000 : 20000
        running: true
        repeat: true
        onTriggered: {
            root.refreshState()
            if (AppState.wifiPopupOpen && root.wifiEnabled && !root.scanning) {
                root.scanWifi(false)
            }
        }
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
            if (AppState.wifiPopupOpen) {
                root.scanWifi(true)
            }
            if (AppState.activeMenuPopup === "hotspot") {
                root.refreshHotspotCreds()
            }
        }
    }

    Component.onCompleted: refreshState()
}
