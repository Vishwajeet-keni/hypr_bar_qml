import QtQuick
import Quickshell

import "../config"

PopupWindow {
    id: calendarWin

    property var anchorWindow

    anchor.window: anchorWindow
    anchor.rect.x: Math.round(AppState.calendarAnchorX + AppState.calendarAnchorWidth / 2 - implicitWidth / 2)
    anchor.rect.y: anchorWindow ? anchorWindow.height : 0
    anchor.adjustment: PopupAdjustment.SlideX

    // Fixed geometry prevents Wayland surface resizing/shaking when switching months
    readonly property int cardWidth: 266
    readonly property int cardHeight: 256
    readonly property int edgeMargin: 24

    implicitWidth: cardWidth + edgeMargin * 2
    implicitHeight: cardHeight + edgeMargin * 2
    visible: AppState.calendarOpen || glassCard.opacity > 0.001 || openAnim.running || closeAnim.running
    color: "transparent"
    // Do not bind Region.item to glassCard directly: Scale/Translate in transform shrinks the Wayland input mask
    mask: Region {
        x: Math.round(glassCard.x)
        y: Math.round(glassCard.y)
        width: AppState.calendarOpen ? glassCard.width : 0
        height: AppState.calendarOpen ? glassCard.height : 0
        radius: Math.round(glassCard.radius)
    }

    readonly property var now: new Date()
    property int viewYear: new Date().getFullYear()
    property int viewMonth: new Date().getMonth()

    Connections {
        target: AppState
        function onCalendarOpenChanged() {
            if (AppState.calendarOpen) {
                const wasVisible = calendarWin.visible
                closeAnim.stop()
                if (!wasVisible) {
                    cardScale.xScale = 0.78
                    cardScale.yScale = 0.35
                    glassCard.yOffset = -14
                    glassCard.opacity = 0.0
                    glassCard.radius = 28
                }
                openAnim.restart()
            } else {
                openAnim.stop()
                closeAnim.restart()
            }
        }
    }

    ParallelAnimation {
        id: openAnim
        NumberAnimation { target: cardScale; property: "xScale"; to: 1.0; duration: 320; easing.type: Easing.OutCubic }
        NumberAnimation { target: cardScale; property: "yScale"; to: 1.0; duration: 340; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
        NumberAnimation { target: glassCard; property: "yOffset"; to: 0; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.22, 1.0, 0.36, 1.0] }
        NumberAnimation { target: glassCard; property: "opacity"; to: 1.0; duration: 240; easing.type: Easing.OutCubic }
        NumberAnimation { target: glassCard; property: "radius"; to: 18; duration: 320; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: closeAnim
        NumberAnimation { target: cardScale; property: "xScale"; to: 0.85; duration: 190; easing.type: Easing.InCubic }
        NumberAnimation { target: cardScale; property: "yScale"; to: 0.50; duration: 190; easing.type: Easing.InCubic }
        NumberAnimation { target: glassCard; property: "yOffset"; to: -12; duration: 190; easing.type: Easing.InQuad }
        NumberAnimation { target: glassCard; property: "opacity"; to: 0.0; duration: 180; easing.type: Easing.InCubic }
        NumberAnimation { target: glassCard; property: "radius"; to: 28; duration: 190; easing.type: Easing.InCubic }
    }

    onVisibleChanged: {
        if (visible && AppState.calendarOpen) {
            const d = new Date()
            viewYear = d.getFullYear()
            viewMonth = d.getMonth()
        }
    }

    function nextMonth() {
        if (viewMonth === 11) {
            viewMonth = 0
            viewYear++
        } else {
            viewMonth++
        }
    }

    function prevMonth() {
        if (viewMonth === 0) {
            viewMonth = 11
            viewYear--
        } else {
            viewMonth--
        }
    }

    function monthName(m) {
        return ["January", "February", "March", "April", "May", "June",
                "July", "August", "September", "October", "November", "December"][m]
    }

    // ── Fluid Water-Drop Frosted Glass Card ──
    Rectangle {
        id: glassCard

        property real yOffset: -14

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 8

        width: calendarWin.cardWidth
        height: calendarWin.cardHeight
        radius: 18
        opacity: 0.0
        color: Colors.menuGlassBg
        border.color: Qt.rgba(1, 1, 1, 0.22)
        border.width: 1

        transform: [
            Scale {
                id: cardScale
                origin.x: glassCard.width / 2
                origin.y: 0
                xScale: 0.78
                yScale: 0.35
            },
            Translate {
                y: glassCard.yOffset
            }
        ]

        // Soft borderless top catch-light sheen
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: Math.max(1, parent.radius - 1)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.10) }
                GradientStop { position: 0.42; color: Qt.rgba(1, 1, 1, 0.02) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        HoverHandler {
            onHoveredChanged: {
                if (!AppState.calendarOpen) return
                if (hovered) {
                    AppState.cancelCalendarClose()
                } else {
                    AppState.scheduleCalendarClose()
                }
            }
        }

        Column {
            id: col
            anchors.centerIn: parent
            spacing: 6

                    // ── Top Header Pill (< Month >   < Year >) ──
                    Rectangle {
                        id: headerPill
                        width: gridContent.implicitWidth + 8
                        height: 28
                        radius: 10
                        color: Colors.menuSurfaceBg
                        border.color: Colors.menuInnerBorder
                        border.width: 1

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10

                            // Month navigator: < Month > (Fixed width so changing month names never shifts the header)
                            Item {
                                width: 110
                                height: parent.height

                                Row {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 6

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "<"
                                        color: mPrevMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                                        font.family: Vars.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Vars.fontBoldWeight
                                        MouseArea {
                                            id: mPrevMa
                                            anchors.fill: parent
                                            anchors.margins: -4
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: calendarWin.prevMonth()
                                        }
                                    }

                                    Text {
                                        width: 76
                                        horizontalAlignment: Text.AlignHCenter
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: calendarWin.monthName(calendarWin.viewMonth)
                                        color: Colors.menuTextPrimary
                                        font.family: Vars.fontFamily
                                        font.pixelSize: 13
                                        font.weight: Vars.fontBoldWeight
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: ">"
                                        color: mNextMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                                        font.family: Vars.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Vars.fontBoldWeight
                                        MouseArea {
                                            id: mNextMa
                                            anchors.fill: parent
                                            anchors.margins: -4
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: calendarWin.nextMonth()
                                        }
                                    }
                                }
                            }

                            // Spacer
                            Item {
                                width: parent.width - 196
                                height: 1
                            }

                            // Year navigator: < Year >
                            Item {
                                width: 66
                                height: parent.height

                                Row {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 6

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "<"
                                        color: yPrevMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                                        font.family: Vars.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Vars.fontBoldWeight
                                        MouseArea {
                                            id: yPrevMa
                                            anchors.fill: parent
                                            anchors.margins: -4
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: calendarWin.viewYear--
                                        }
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: String(calendarWin.viewYear)
                                        color: Colors.menuTextPrimary
                                        font.family: Vars.fontFamily
                                        font.pixelSize: 13
                                        font.weight: Vars.fontBoldWeight
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: ">"
                                        color: yNextMa.containsMouse ? Colors.menuTextPrimary : Colors.menuTextMuted
                                        font.family: Vars.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Vars.fontBoldWeight
                                        MouseArea {
                                            id: yNextMa
                                            anchors.fill: parent
                                            anchors.margins: -4
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: calendarWin.viewYear++
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ── Grid Area ──
                    Column {
                        id: gridContent
                        spacing: 4

                        // Day headers pill strip
                        Rectangle {
                            width: dayGrid.implicitWidth + 8
                            height: 24
                            radius: 10
                            color: Colors.menuSurfaceBg
                            border.color: Colors.menuInnerBorder
                            border.width: 1

                            Grid {
                                id: dayGrid
                                columns: 7
                                spacing: 4
                                anchors.centerIn: parent

                                Repeater {
                                    model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                                    delegate: Item {
                                        width: 30
                                        height: 20

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData
                                            color: Colors.menuTextMuted
                                            font.family: Vars.fontFamily
                                            font.pixelSize: 11
                                        }
                                    }
                                }
                            }
                        }

                        // Month Numbers Grid (Always locked to 42 cells / 6 rows so height never jumps)
                        Grid {
                            columns: 7
                            spacing: 4
                            anchors.horizontalCenter: parent.horizontalCenter

                            Repeater {
                                model: {
                                    const y = calendarWin.viewYear
                                    const m = calendarWin.viewMonth
                                    const firstDayIndex = new Date(y, m, 1).getDay()
                                    const daysInMonth = new Date(y, m + 1, 0).getDate()
                                    const prevMonthDays = new Date(y, m, 0).getDate()

                                    const cells = []
                                    for (let i = firstDayIndex - 1; i >= 0; i--) {
                                        cells.push({ day: prevMonthDays - i, isCurrentMonth: false })
                                    }
                                    for (let d = 1; d <= daysInMonth; d++) {
                                        cells.push({ day: d, isCurrentMonth: true })
                                    }
                                    // Always pad to 42 (6 rows) so switching months never resizes the card
                                    const remaining = 42 - cells.length
                                    for (let n = 1; n <= remaining; n++) {
                                        cells.push({ day: n, isCurrentMonth: false })
                                    }
                                    return cells
                                }

                                delegate: Item {
                                    id: dayCell
                                    required property var modelData
                                    width: 30
                                    height: 24

                                    readonly property bool isToday: modelData.isCurrentMonth
                                        && modelData.day === calendarWin.now.getDate()
                                        && calendarWin.viewMonth === calendarWin.now.getMonth()
                                        && calendarWin.viewYear === calendarWin.now.getFullYear()

                                    // Rounded pill for current date / hover
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 28
                                        height: 22
                                        radius: height / 2
                                        color: dayCell.isToday
                                            ? Colors.macBlue
                                            : (cellHover.hovered ? Colors.menuSurfaceHoverBg : "transparent")
                                        border.color: dayCell.isToday ? Qt.rgba(1, 1, 1, 0.22) : "transparent"
                                        border.width: 1
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: String(modelData.day)
                                        color: {
                                            if (dayCell.isToday) return "#ffffff"
                                            if (!modelData.isCurrentMonth) return Colors.menuTextTertiary
                                            return Colors.menuTextPrimary
                                        }
                                        font.family: Vars.fontFamily
                                        font.pixelSize: 12
                                        font.weight: dayCell.isToday ? Vars.fontBoldWeight : Vars.fontWeight
                                    }

                                    HoverHandler {
                                        id: cellHover
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }