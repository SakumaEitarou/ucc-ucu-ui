import QtQuick 2.15
import QtQuick.Layouts 1.15

Item {
    id: root
    property color card: "#1a1a24"
    property color cardBorder: "#2a2a40"
    property color textMain: "#ffffff"
    property color textSub: "#9a9ab0"
    property color accent: "#6c5cff"
    readonly property int unit: Math.max(13, Math.min(54, Math.floor((root.width / (root.width < 1400 ? 1 : 2) - 96) / 20.6)))
    readonly property int previewH: unit * 7 + 40
    property var palette: ["#00e63a","#7b2fff","#00e5cc","#ff2e88","#ffcc00","#ff2200","#ffffff"]
    property int lbBright: Telemetry.lbBrightness
    property bool lbDragging: false
    property string lbEffect: "Static"
    property real lbSpeed: 1.0
    property string lbSelColor: ""
    function hex2(v){ var h = Math.round(v).toString(16); return h.length < 2 ? "0" + h : h }
    function rgbHex(r,g,b){ return "#" + hex2(r) + hex2(g) + hex2(b) }
    function parts(hex){ return [parseInt(hex.substr(1,2),16), parseInt(hex.substr(3,2),16), parseInt(hex.substr(5,2),16)] }
    readonly property string lbColor: rgbHex(Telemetry.lbRed, Telemetry.lbGreen, Telemetry.lbBlue)
    function applyLb(colorHex, brightness){
        lbSelColor = colorHex
        var p = parts(colorHex)
        if (lbEffect === "Static") { Telemetry.setLightBar(brightness, p[0], p[1], p[2]); return }
        pushLbEffect()
    }
    function pushLbEffect(){
        var hex = lbSelColor !== "" ? lbSelColor : lbColor
        var p = parts(hex)
        var r = Math.round(255 * Math.pow(p[0]/255, 2.0) * 0.55)
        var g = Math.round(255 * Math.pow(p[1]/255, 2.0))
        var b = Math.round(255 * Math.pow(p[2]/255, 2.0) * 0.92)
        Telemetry.setLightBarEffect(JSON.stringify({effect: lbEffect, speed: lbSpeed,
            brightness: lbBright > 0 ? lbBright : 50, red: r, green: g, blue: b}))
    }
    Connections {
        target: Telemetry
        function onUpdated(){ if (!root.lbDragging) root.lbBright = Telemetry.lbBrightness }
    }

    Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: col.implicitHeight + 48
        clip: true
        ColumnLayout {
            id: col
            x: 24; y: 24
            width: parent.width - 48
            spacing: 16
            Text { text: "Light Bar"; color: textMain; font.pixelSize: 22; font.bold: true }
            Text { text: "Front light bar • XMG NEO A25"; color: textSub; font.pixelSize: 11 }
                Rectangle { Layout.fillWidth: true; implicitHeight: lbCol.implicitHeight + 28; color: card; radius: 16; border.color: cardBorder; border.width: 1
                    ColumnLayout { id: lbCol; anchors.fill: parent; anchors.margins: 14; spacing: 12
                        RowLayout { Text { text: "LIGHT BAR"; color: textSub; font.pixelSize: 10; font.bold: true }
                            Item { Layout.fillWidth: true }
                            Text { text: Telemetry.lbAvailable ? "rgb:lightbar" : "not detected"; color: textSub; font.pixelSize: 10 } }
                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: previewH; color: "#0f0f14"; radius: 10
                            Item { anchors.centerIn: parent; width: parent.width - 56; height: previewH - 30
                                // laptop front edge silhouette
                                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.16; width: parent.width; height: parent.height * 0.44; radius: 12
                                    color: "#0d0d14"; border.color: "#262633"; border.width: 1 }
                                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.16 + 10; width: parent.width - 36; height: 3; radius: 2; color: "#1c1c28" }
                                // glow
                                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.52 - 22; width: parent.width - 28; height: 44; radius: 22
                                    color: lbColor; opacity: lbBright > 0 ? 0.10 + lbBright/100*0.16 : 0 }
                                // the strip itself, on the front edge
                                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.52 - 7; width: parent.width - 44; height: 15; radius: 8
                                    color: lbBright > 0 ? lbColor : "#15151d"; opacity: lbBright > 0 ? 0.35 + lbBright/100*0.65 : 1
                                    border.color: lbBright > 0 ? Qt.lighter(lbColor, 1.35) : "#2a2a3a"; border.width: 1 }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.66
                                       text: lbBright > 0 ? "FRONT EDGE  •  " + lbColor.toUpperCase() + "  •  " + lbBright + "%" : "FRONT EDGE  •  OFF"
                                       color: textSub; font.pixelSize: 10; font.letterSpacing: 1.5 }
                            }
                        }
                        RowLayout { spacing: 8
                            Repeater { model: palette
                                Rectangle { width: 30; height: 30; radius: 15; color: modelData; border.color: lbColor===modelData?"white":"transparent"; border.width: 2
                                    MouseArea { anchors.fill: parent; onClicked: applyLb(modelData, lbBright > 0 ? lbBright : 50) } }
                            }
                            Item { Layout.fillWidth: true }
                            Rectangle { width: 74; height: 30; radius: 8; color: "#252530"
                                Text { anchors.centerIn: parent; text: "Off"; color: textSub; font.pixelSize: 11 }
                                MouseArea { anchors.fill: parent; onClicked: { lbEffect = "Static"; applyLb(lbColor, 0) } } }
                        }
                        RowLayout { spacing: 12
                            Text { text: "Brightness"; color: textSub; font.pixelSize: 11 }
                            Rectangle { id: lbTrack; Layout.fillWidth: true; height: 6; radius: 3; color: "#2a2a3a"
                                Rectangle { width: parent.width*lbBright/100; height: parent.height; radius: 3; color: lbColor }
                                Rectangle { x: parent.width*lbBright/100 - 8; y: -5; width: 16; height: 16; radius: 8; color: "white"; border.color: accent; border.width: 2 }
                                MouseArea { anchors.fill: parent; anchors.margins: -14; preventStealing: true
                                    function setFromX(mx){ lbBright = Math.round(Math.max(0, Math.min(1, mx / lbTrack.width)) * 100) }
                                    onPressed: { lbDragging = true; setFromX(mouse.x) }
                                    onPositionChanged: if (pressed) setFromX(mouse.x)
                                    onReleased: { lbDragging = false; applyLb(lbColor, lbBright) } }
                            }
                            Rectangle { width: 48; height: 22; radius: 6; color: "#2a2a40"
                                Text { anchors.centerIn: parent; text: lbBright + "%"; color: "white"; font.bold: true; font.pixelSize: 11 } }
                        }
                        RowLayout { Layout.fillWidth: true; spacing: 8
                            Repeater { model: ["Static", "Breathing", "Rainbow", "Aurora"]
                                Rectangle { Layout.fillWidth: true; height: 32; radius: 8
                                    color: lbEffect === modelData ? accent : "#252530"
                                    Text { anchors.centerIn: parent; text: modelData; color: lbEffect === modelData ? "white" : textSub; font.pixelSize: 11; font.bold: lbEffect === modelData }
                                    MouseArea { anchors.fill: parent; onClicked: { lbEffect = modelData; if (lbBright === 0) lbBright = 50; if (modelData === "Static") applyLb(lbSelColor !== "" ? lbSelColor : lbColor, lbBright); else pushLbEffect() } } }
                            }
                        }
                        RowLayout { Layout.fillWidth: true; spacing: 12; visible: lbEffect !== "Static"
                            Text { text: "Effect speed"; color: textMain; font.pixelSize: 12 }
                            Rectangle { id: lbSpdTrack; Layout.fillWidth: true; height: 6; radius: 3; color: "#2a2a3a"
                                Rectangle { width: parent.width * (lbSpeed - 0.25) / 2.75; height: parent.height; radius: 3; color: accent }
                                Rectangle { x: parent.width * (lbSpeed - 0.25) / 2.75 - 8; y: -5; width: 16; height: 16; radius: 8; color: "white"; border.color: accent; border.width: 2 }
                                MouseArea { anchors.fill: parent; anchors.margins: -14; preventStealing: true
                                    function setFromX(mx){ lbSpeed = Math.round((0.25 + Math.max(0, Math.min(1, mx / lbSpdTrack.width)) * 2.75) * 20) / 20 }
                                    onPressed: setFromX(mouse.x)
                                    onPositionChanged: if (pressed) setFromX(mouse.x)
                                    onReleased: pushLbEffect() }
                            }
                            Rectangle { width: 56; height: 22; radius: 6; color: "#2a2a40"
                                Text { anchors.centerIn: parent; text: lbSpeed.toFixed(2) + "x"; color: "white"; font.bold: true; font.pixelSize: 11 } }
                        }
                    }
                }
        }
    }
}
