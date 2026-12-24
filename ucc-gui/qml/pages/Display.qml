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
            Text { text: "Display"; color: textMain; font.pixelSize: 22; font.bold: true }
            Text { text: "Internal display brightness and webcam • XMG NEO A25"; color: textSub; font.pixelSize: 11 }
            Rectangle { Layout.fillWidth: true; implicitHeight: 140; color: card; radius: 16; border.color: cardBorder; border.width: 1
                ColumnLayout { anchors.fill: parent; anchors.margins: 14; spacing: 10
                    Text { text: "DISPLAY & CAMERA"; color: textSub; font.pixelSize: 10; font.bold: true }
                    RowLayout { Layout.fillWidth: true; spacing: 28
                        RowLayout { spacing: 10
                            Text { text: "Webcam"; color: textMain; font.pixelSize: 12 }
                            Rectangle { width: 44; height: 24; radius: 12; color: Telemetry.webcam ? accent : "#2a2a3a"
                                Rectangle { x: Telemetry.webcam ? 22 : 2; y: 2; width: 20; height: 20; radius: 10; color: "white"
                                    Behavior on x { NumberAnimation { duration: 140 } } }
                                MouseArea { anchors.fill: parent; onClicked: Telemetry.setWebcam(!Telemetry.webcam) } }
                        }
                        RowLayout { Layout.fillWidth: true; spacing: 12
                            Text { text: "Internal display"; color: textMain; font.pixelSize: 12 }
                            Rectangle { id: dispTrack; Layout.fillWidth: true; height: 6; radius: 3; color: "#2a2a3a"
                                Rectangle { width: parent.width * Telemetry.displayBrightness / 100; height: parent.height; radius: 3; color: accent }
                                Rectangle { x: parent.width * Telemetry.displayBrightness / 100 - 8; y: -5; width: 16; height: 16; radius: 8; color: "white"; border.color: accent; border.width: 2 }
                                MouseArea { anchors.fill: parent; anchors.margins: -14; preventStealing: true
                                    function setFromX(mx){ var v = Math.round(Math.max(0, Math.min(1, mx / dispTrack.width)) * 100); Telemetry.setDisplayBrightness(v) }
                                    onPressed: setFromX(mouse.x)
                                    onPositionChanged: if (pressed) setFromX(mouse.x) }
                            }
                            Rectangle { width: 48; height: 22; radius: 6; color: "#2a2a40"
                                Text { anchors.centerIn: parent; text: Telemetry.displayBrightness + "%"; color: "white"; font.bold: true; font.pixelSize: 11 } }
                        }
                    }
                }
            }
        }
    }
}
