import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15

Window {
    id: win
    visible: true
    width: 1440
    height: 900
    title: "UCC - XMG Neo A25 UCU Edition"
    color: "#121216"

    property color sidebar: "#17171c"
    property color card: "#1e1e26"
    property color cardBorder: "#2a2a36"
    property color textMain: "#e8e8f0"
    property color textSub: "#8a8aa0"
    property color textDim: "#5a5a6a"
    property color accent: "#7c5cfc"
    property string currentPage: "Dashboard"

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.preferredWidth: 260
            Layout.fillHeight: true
            color: sidebar
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 58
                    color: "#1e1e26"
                    radius: 12
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12
                        Rectangle { width: 36; height: 36; radius: 10; color: accent
                            Text { anchors.centerIn: parent; text: "◧"; color: "white"; font.pixelSize: 18; font.bold: true }
                        }
                        ColumnLayout { spacing: 1
                            Text { text: "XMG NEO 17 A25"; color: textMain; font.pixelSize: 12; font.bold: true }
                            Text { text: "9955HX3D • RTX 5090 • Hydro"; color: textDim; font.pixelSize: 10 }
                        }
                        Item { Layout.fillWidth: true }
                        Text { text: "›"; color: textDim; font.pixelSize: 14 }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 14
                    spacing: 4

                    Rectangle { Layout.fillWidth: true; height: 42; radius: 12; color: currentPage==="Dashboard" ? accent : "transparent"
                        RowLayout { anchors.fill: parent; anchors.margins: 14; spacing: 14
                            Text { text: "◧"; color: currentPage==="Dashboard" ? "white" : textSub; font.pixelSize: 18 }
                            Text { text: "Dashboard"; color: currentPage==="Dashboard" ? "white" : textSub; font.pixelSize: 14; font.bold: currentPage==="Dashboard" }
                        }
                        MouseArea { anchors.fill: parent; onClicked: { currentPage="Dashboard"; loader.source="pages/Dashboard.qml" } }
                    }
                    Repeater { model: [
                        {name:"Presets", icon:"⚡", page:"Presets", file:"pages/Presets.qml"},
                        {name:"Fan Control", icon:"🌀", page:"FanControl", file:"pages/FanControl.qml"},
                        {name:"Keyboard", icon:"⌨", page:"Keyboard", file:"pages/Keyboard.qml"},
                        {name:"Light Bar", icon:"💡", page:"LightBar", file:"pages/LightBar.qml"},
                        {name:"Hydro UI", icon:"💧", page:"HydroUI", file:"pages/Hydro.qml"}
                    ]
                        Rectangle { Layout.fillWidth: true; height: 42; radius: 12; color: currentPage===modelData.page ? accent : "transparent"
                            RowLayout { anchors.fill: parent; anchors.margins: 14; spacing: 14
                                Text { text: modelData.icon; color: currentPage===modelData.page ? "white" : textSub; font.pixelSize: 16 }
                                Text { text: modelData.name; color: currentPage===modelData.page ? "white" : textSub; font.pixelSize: 14 }
                                Item { Layout.fillWidth: true }
                            }
                            MouseArea { anchors.fill: parent; onClicked: { currentPage=modelData.page; loader.source=modelData.file } }
                        }
                    }

                    Text { text: "SYSTEM"; color: textDim; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.5; Layout.topMargin: 18; Layout.leftMargin: 14 }
                    Repeater { model: ["Battery","Display"]
                        Rectangle { Layout.fillWidth: true; height: 38; radius: 10; color: currentPage===modelData ? accent : "transparent"
                            RowLayout { anchors.fill: parent; anchors.margins: 14; spacing: 14
                                Text { text: index===0?"🔋":"🖥"; color: currentPage===modelData ? "white" : textSub; font.pixelSize: 16 }
                                Text { text: modelData; color: currentPage===modelData ? "white" : textSub; font.pixelSize: 13 }
                            }
                            MouseArea { anchors.fill: parent; enabled: modelData==="Display"
                                        onClicked: { currentPage="Display"; loader.source="pages/Display.qml" } }
                        }
                    }
                    Text { text: "APP"; color: textDim; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.5; Layout.topMargin: 14; Layout.leftMargin: 14 }
                    Repeater { model: ["Settings","About"]
                        Rectangle { Layout.fillWidth: true; height: 38; radius: 10; color: "transparent"
                            RowLayout { anchors.fill: parent; anchors.margins: 14; spacing: 14
                                Text { text: index===0?"⚙":"ⓘ"; color: textSub; font.pixelSize: 16 }
                                Text { text: modelData; color: textSub; font.pixelSize: 13 }
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 80
                    color: "#1e1e2e"
                    radius: 14
                    border.color: "#2a2a40"
                    border.width: 1
                    RowLayout { anchors.fill: parent; anchors.margins: 12; spacing: 12
                        Rectangle { width: 36; height: 36; radius: 18; color: accent
                            Text { anchors.centerIn: parent; text: "≈"; color: "white"; font.pixelSize: 18 }
                        }
                        ColumnLayout { spacing: 2; Layout.fillWidth: true
                            Text { text: "Hydro Loop"; color: textMain; font.pixelSize: 12; font.bold: true }
                            Text { text: "Pump " + (Telemetry.waterPump>0?Telemetry.waterPump*33:72) + "% • Coolant 38°C • Flow OK • #" + Telemetry.waterFan; color: textSub; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                        }
                    }
                }
                RowLayout { Layout.fillWidth: true; Layout.topMargin: 10
                    Text { text: "ucc-gui 2.8.1"; color: textDim; font.pixelSize: 10 }
                    Item { Layout.fillWidth: true }
                    Rectangle { width: 7; height: 7; radius: 3.5; color: "#3dd598" }
                    Text { text: "daemon running"; color: "#3dd598"; font.pixelSize: 9 }
                }
            }
        }

        Rectangle { Layout.fillWidth: true; Layout.fillHeight: true; color: "#121216"
            Loader { id: loader; anchors.fill: parent; anchors.bottomMargin: 0; source: "pages/Dashboard.qml" }
            
        }
    }
}
