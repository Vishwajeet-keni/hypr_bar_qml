pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/hyprbar"
    readonly property string statePath: stateDir + "/state.json"

    property var values: ({})
    property bool ready: false
    property bool _dirReady: false
    property bool _pendingWrite: false

    signal stateLoaded()

    function getValue(key) {
        return (values && Object.prototype.hasOwnProperty.call(values, key)) ? values[key] : undefined
    }

    function setValue(key, value) {
        const next = Object.assign({}, root.values)
        next[key] = value
        root.values = next
        flush()
    }

    function setValues(patch) {
        const next = Object.assign({}, root.values, patch)
        root.values = next
        flush()
    }

    function flush() {
        if (!_dirReady) {
            _pendingWrite = true
            if (!mkdirProc.running) {
                mkdirProc.exec(["mkdir", "-p", root.stateDir])
            }
            return
        }
        _pendingWrite = false
        stateFile.setText(JSON.stringify(root.values, null, 2) + "\n")
    }

    FileView {
        id: stateFile
        path: root.statePath
        atomicWrites: true
        watchChanges: false
        printErrors: false

        onLoaded: {
            try {
                const parsed = JSON.parse(stateFile.text())
                if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
                    root.values = parsed
                }
            } catch (e) {
                console.warn("PersistService: failed to parse state.json:", e)
            }
            root.ready = true
            root.stateLoaded()
        }

        onLoadFailed: (error) => {
            if (error !== FileViewError.FileNotFound) {
                console.warn("PersistService: failed to load state.json:", FileViewError.toString(error))
            }
            root.ready = true
            root.stateLoaded()
        }
    }

    Process {
        id: mkdirProc
        onExited: (exitCode) => {
            if (exitCode === 0) {
                root._dirReady = true
                if (root._pendingWrite) {
                    root.flush()
                }
            }
        }
    }

    Component.onCompleted: {
        mkdirProc.exec(["mkdir", "-p", root.stateDir])
    }
}
