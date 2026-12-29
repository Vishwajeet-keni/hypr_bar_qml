import QtQuick
import QtQuick.Layouts

import "../../assets"
import "../../config"
import "../../services"

Item {
    id: root
    implicitWidth:  row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: 8

        RowLayout {
            spacing: 5
            Text {
                text: Icons.system_stats.cpu
                color: Colors.systemStateColor(SystemStatsService.cpuState)
                font.family: Vars.iconFontFamily
                font.pixelSize: Vars.fontBase
            }
            Text {
                text: SystemStatsService.cpuUsage + "%"
                color: Colors.systemStateColor(SystemStatsService.cpuState)
                font.family: Vars.fontFamily
                font.pixelSize: Vars.fontBase
                font.weight: Vars.fontBoldWeight
                font.features: Vars.tabularFeatures
            }
        }

        RowLayout {
            spacing: 5
            Text {
                text: Icons.system_stats.mem
                color: Colors.systemStateColor(SystemStatsService.memState)
                font.family: Vars.iconFontFamily
                font.pixelSize: Vars.fontBase
            }
            Text {
                text: SystemStatsService.memUsage + "%"
                color: Colors.systemStateColor(SystemStatsService.memState)
                font.family: Vars.fontFamily
                font.pixelSize: Vars.fontBase
                font.weight: Vars.fontBoldWeight
                font.features: Vars.tabularFeatures
            }
        }

        RowLayout {
            spacing: 5
            Text {
                text: Icons.tempIcon(SystemStatsService.tempState)   
                color: Colors.systemStateColor(SystemStatsService.tempState)
                font.family: Vars.iconFontFamily
                font.pixelSize: Vars.fontBase
            }
            Text {
                text: SystemStatsService.tempLvl + "\u00b0C"
                color: Colors.systemStateColor(SystemStatsService.tempState)
                font.family: Vars.fontFamily
                font.pixelSize: Vars.fontBase
                font.weight: Vars.fontBoldWeight
                font.features: Vars.tabularFeatures
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        // cursorShape: Qt.PointingHandCursor
        onClicked: AppState.systemGraphOpen = !AppState.systemGraphOpen
    }
}