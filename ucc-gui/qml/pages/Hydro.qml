import QtQuick 2.15
import QtQuick.Layouts 1.15

Item {
    id: root
    anchors.fill: parent
    property color card: "#1a1a24"
    property color cardBorder: "#2a2a40"
    property color textMain: "#ffffff"
    property color textSub: "#9a9ab0"
    property color accent: "#6c5cff"
    property color accent2: "#4ecdc4"

    function pumpPct(v) {
        if(v<=0) return 66
        if(v===1) return 33
        if(v===2) return 66
        if(v===3) return 100
        return v
    }
    function pumpLabel(v) {
        if(v===0) return "Med"
        if(v===1) return "Low"
        if(v===2) return "Med"
        if(v===3) return "High"
        return v+"%"
    }

    Flickable {
        anchors.fill: parent
        anchors.margins: 16
        contentHeight: col.implicitHeight + 20
        clip: false
        ColumnLayout {
            id: col
            width: parent.width
            spacing: 14
            Text { text: "Hydro UI — OASIS Mk2-V4"; color: textMain; font.pixelSize: 22; font.bold: true }
            Text { text: "Liquid cooling telemetry • Pump " + pumpLabel(Telemetry.waterPump) + " " + pumpPct(Telemetry.waterPump) + "% • " + Telemetry.waterFan + " RPM"; color: textSub; font.pixelSize: 11 }

            // Main hydro card
            Rectangle { Layout.fillWidth: true; implicitHeight: 220; color: card; radius: 16; border.color: accent; border.width: 1.2
                ColumnLayout { anchors.fill: parent; anchors.margins: 16; spacing: 12
                    RowLayout { Text { text: "OASIS Cooling Loop"; color: textMain; font.bold: true; font.pixelSize: 14 } Item { Layout.fillWidth: true } Rectangle { width: 10; height: 10; radius: 5; color: "#3dd598" } Text { text: "Connected"; color: "#3dd598"; font.pixelSize: 10 } }
                    GridLayout { columns: root.width<700?2:4; columnSpacing: 10; rowSpacing: 10; Layout.fillWidth: true
                        Rectangle { Layout.fillWidth: true; height: 64; color: "#15151d"; radius: 10; ColumnLayout { anchors.centerIn: parent; Text { Layout.alignment: Qt.AlignHCenter; text: "PUMP"; color: textSub; font.pixelSize: 7 } Text { Layout.alignment: Qt.AlignHCenter; text: pumpLabel(Telemetry.waterPump); color: textMain; font.bold: true; font.pixelSize: 18 } Text { Layout.alignment: Qt.AlignHCenter; text: pumpPct(Telemetry.waterPump) + "% • " + Telemetry.waterPumpLevel; color: accent; font.pixelSize: 9; font.bold: true } } }
                        Rectangle { Layout.fillWidth: true; height: 64; color: "#15151d"; radius: 10; ColumnLayout { anchors.centerIn: parent; Text { Layout.alignment: Qt.AlignHCenter; text: "FAN"; color: textSub; font.pixelSize: 7 } Text { Layout.alignment: Qt.AlignHCenter; text: Telemetry.waterFan + " RPM"; color: textMain; font.bold: true; font.pixelSize: 16 } Text { Layout.alignment: Qt.AlignHCenter; text: "Radiator"; color: textSub; font.pixelSize: 8 } } }
                        Rectangle { Layout.fillWidth: true; height: 64; color: "#15151d"; radius: 10; ColumnLayout { anchors.centerIn: parent; Text { Layout.alignment: Qt.AlignHCenter; text: "COOLANT"; color: textSub; font.pixelSize: 7 } Text { Layout.alignment: Qt.AlignHCenter; text: "38.2°C"; color: textMain; font.bold: true; font.pixelSize: 16 } Text { Layout.alignment: Qt.AlignHCenter; text: "Loop temp"; color: textSub; font.pixelSize: 8 } } }
                        Rectangle { Layout.fillWidth: true; height: 64; color: "#15151d"; radius: 10; ColumnLayout { anchors.centerIn: parent; Text { Layout.alignment: Qt.AlignHCenter; text: "FLOW"; color: textSub; font.pixelSize: 7 } Text { Layout.alignment: Qt.AlignHCenter; text: "2.1 L/m"; color: textMain; font.bold: true; font.pixelSize: 16 } Text { Layout.alignment: Qt.AlignHCenter; text: "24 dB"; color: accent2; font.pixelSize: 9; font.bold: true } } }
                    }
                    Rectangle { Layout.fillWidth: true; height: 6; radius: 3; color: "#2a2a3a"; Rectangle { width: parent.width * (pumpPct(Telemetry.waterPump)/100); height: parent.height; radius: 3; color: accent } }
                }
            }

            RowLayout { Layout.fillWidth: true; spacing: 12
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 120; color: card; radius: 14; border.color: cardBorder; border.width: 1
                    ColumnLayout { anchors.fill: parent; anchors.margins: 14; spacing: 8
                        Text { text: "Pump Curve"; color: textMain; font.bold: true; font.pixelSize: 12 }
                        Canvas { Layout.fillWidth: true; Layout.preferredHeight: 70
                            onPaint: { var ctx=getContext("2d"); ctx.reset(); var w=width,h=height; ctx.strokeStyle=accent; ctx.lineWidth=2; ctx.beginPath(); ctx.moveTo(0,h*0.8); ctx.bezierCurveTo(w*0.3,h*0.7,w*0.6,h*0.3,w,h*0.2); ctx.stroke(); }
                        }
                    }
                }
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 120; color: card; radius: 14; border.color: cardBorder; border.width: 1
                    ColumnLayout { anchors.fill: parent; anchors.margins: 14; spacing: 8
                        Text { text: "Noise Profile"; color: textMain; font.bold: true; font.pixelSize: 12 }
                        RowLayout { spacing: 6
                            Repeater { model: ["22 dB","28 dB","38 dB","45 dB"]
                                Rectangle { Layout.fillWidth: true; height: 28; color: index===1? "#2a224a" : "#15151d"; radius: 7; border.color: index===1?accent:"transparent"; border.width: 1; Text { anchors.centerIn: parent; text: modelData; color: index===1?"white":textSub; font.pixelSize: 9; font.bold: index===1 } }
                            }
                        }
                    }
                }
            }
        }
    }
}
