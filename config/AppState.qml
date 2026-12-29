pragma Singleton
import QtQuick

QtObject {
    id: state

    // Menu & sub-popup state ("", "main", "wifi", "bluetooth", "hotspot", "power")
    property string activeMenuPopup: ""
    readonly property bool wifiPopupOpen: activeMenuPopup === "wifi"
    readonly property bool bluetoothPopupOpen: activeMenuPopup === "bluetooth"
    readonly property bool anyMenuOpen: activeMenuPopup !== ""

    property bool menuInputFocused: false
    property real menuAnchorX: 0
    property real menuAnchorWidth: 0
    property real menuIconCenterX: 0

    property bool calendarOpen: false

    // Bar-relative position of the TimeDate trigger for popup anchoring
    property real calendarAnchorX: 0
    property real calendarAnchorWidth: 0

    function openMenu(target) {
        menuCloseTimer.stop()
        menuInputFocused = false
        activeMenuPopup = target ? target : "main"
    }

    function toggleMainMenu() {
        menuCloseTimer.stop()
        menuInputFocused = false
        if (anyMenuOpen) {
            activeMenuPopup = ""
        } else {
            activeMenuPopup = "main"
        }
    }

    function closeAllMenus() {
        menuCloseTimer.stop()
        menuInputFocused = false
        activeMenuPopup = ""
    }

    function scheduleMenuClose() {
        if (!menuInputFocused) {
            menuCloseTimer.restart()
        }
    }

    function cancelMenuClose() {
        menuCloseTimer.stop()
    }

    property var menuCloseTimer: Timer {
        interval: 500
        repeat: false
        onTriggered: {
            if (!state.menuInputFocused) {
                state.activeMenuPopup = ""
            }
        }
    }

    function openCalendar() {
        calendarCloseTimer.stop()
        calendarOpen = true
    }

    function toggleCalendar() {
        calendarCloseTimer.stop()
        calendarOpen = !calendarOpen
    }

    function scheduleCalendarClose() {
        calendarCloseTimer.restart()
    }

    function cancelCalendarClose() {
        calendarCloseTimer.stop()
    }

    property var calendarCloseTimer: Timer {
        interval: 500
        repeat: false
        onTriggered: state.calendarOpen = false
    }

    property bool lowBattVisible: false
    property bool lowBattShown: false
}