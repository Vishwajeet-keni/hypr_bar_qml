import QtQuick
import QtQuick.Layouts

import "../../config"
import "../../services"

RowLayout {
    id: root
    spacing: 3

    property real fontSize: Vars.fontBase

    visible: PowerService.ready // no battery on this machine -> widget just isn't shown

    Text {
        text: PowerService.batteryIcon
        color: PowerService.batteryColor
        font.family: "JetBrains Mono Nerd Font"
        font.pixelSize: root.fontSize
    }
    Text {
        text: PowerService.level + "%"
        color: PowerService.batteryColor
        font.family: "JetBrains Mono Nerd Font"
        font.pixelSize: root.fontSize
        font.bold: true
    }
}
