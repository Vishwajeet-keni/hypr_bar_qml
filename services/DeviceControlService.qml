pragma Singleton
import QtQuick
import Quickshell.Io
import Quickshell.Services.Pipewire

import "../config"

Item {
    id: root

    // ── Brightness (brightnessctl) ──
    property real brightness: 0.65
    property bool brightnessAvailable: true
    property bool brightnessDragging: false
    property real _pendingBrightness: -1

    // ── Volume (Quickshell Pipewire) ──
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool audioReady: !!(sink && sink.ready && sink.audio)
    readonly property real volume: audioReady ? Math.max(0.0, Math.min(1.0, sink.audio.volume)) : 0.0
    readonly property bool muted: audioReady ? sink.audio.muted : false

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    function refreshBrightness() {
        if (!readBrightnessProc.running && !brightnessDragging && !setBrightnessProc.running) {
            readBrightnessProc.running = true
        }
    }

    function setBrightness(fraction) {
        const clamped = Math.max(0.01, Math.min(1.0, fraction))
        brightness = clamped
        _pendingBrightness = clamped
        flushBrightness()
    }

    function flushBrightness() {
        if (setBrightnessProc.running || _pendingBrightness < 0) return
        const pct = Math.max(1, Math.min(100, Math.round(_pendingBrightness * 100)))
        _pendingBrightness = -1
        setBrightnessProc.exec(["brightnessctl", "-q", "set", pct + "%"])
    }

    function setVolume(fraction) {
        if (!audioReady) return
        const clamped = Math.max(0.0, Math.min(1.0, fraction))
        if (clamped > 0 && sink.audio.muted) {
            sink.audio.muted = false
        }
        sink.audio.volume = clamped
    }

    function toggleMute() {
        if (!audioReady) return
        sink.audio.muted = !sink.audio.muted
    }

    Process {
        id: readBrightnessProc
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = this.text.trim()
                if (!line) return
                const parts = line.split(",")
                if (parts.length >= 5) {
                    const cur = parseFloat(parts[2])
                    const max = parseFloat(parts[4])
                    if (max > 0 && !isNaN(cur)) {
                        root.brightnessAvailable = true
                        if (!root.brightnessDragging && root._pendingBrightness < 0) {
                            root.brightness = Math.max(0.0, Math.min(1.0, cur / max))
                        }
                    }
                }
            }
        }
        onExited: (exitCode) => {
            if (exitCode !== 0) {
                root.brightnessAvailable = false
            }
        }
    }

    Process {
        id: setBrightnessProc
        onExited: {
            if (root._pendingBrightness >= 0) {
                root.flushBrightness()
            }
        }
    }

    Connections {
        target: AppState
        function onAnyMenuOpenChanged() {
            if (AppState.anyMenuOpen) {
                root.refreshBrightness()
            }
        }
    }

    Timer {
        interval: 3000
        running: AppState.anyMenuOpen
        repeat: true
        onTriggered: root.refreshBrightness()
    }

    Component.onCompleted: refreshBrightness()
}
