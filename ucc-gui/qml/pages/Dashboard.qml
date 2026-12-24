import QtQuick 2.15
import QtQuick.Layouts 1.15
// Dashboard - точный перенос графики макета (первый скрин), БЕЗ сайдбара.
// Сайдбар уже есть в Main.qml, здесь только контент.
Item {
    id: root
    anchors.fill: parent
    // Дизайн-размер макета: всё внутри рисуется в этих координатах,
    // а наружу масштабируется целиком - поэтому внутри карточек ничего не едет
    // Узкое окно (2 окна: высокое и узкое, ширина/высота < 1.05) - одна колонка,
    // иначе две. Только смена дизайн-размера, масштаб остаётся пропорциональным.
    property bool narrow: height > 0 && (width / height < 1.05)
    property real designW: narrow ? 620 : 1220
    // Узкий: 788 (CPU 200 + GPU 200 + Memory 170 + Battery 170 + 3x16) + 16 + Hydro 210 = 1014
    // Широкий: 476 + 16 + 268 = 760
    property real designH: narrow ? 1014 : 760
    property real uiScale: Math.max(0.32, (width - 24) / designW)
    property color bg: "#05070d"
    property color card: "#090d17"
    property color textMain: "#f1f4ff"
    property color textSub: "#9aa8c7"
    property color textDim: "#75809b"
    property color accent: "#8b45ff"
    property color cyan: "#20eaff"
    property color pink: "#ff4f91"
    property color green: "#21f0a5"
    property color badgeBg: "#0d1422"
    property color line: "#1e2436"
    function pumpPct(v) { if(v<=0) return 66; if(v===1) return 33; if(v===2) return 66; if(v===3) return 100; return v }
    function pumpLevel(v) { if(v===1) return 0; if(v===2) return 1; if(v===3) return 2; return 1 }
    Rectangle { anchors.fill: parent; color: bg }
    // Центрированный контейнер: масштабируется целиком, пропорции внутри сохраняются
    Flickable { id: viewport; anchors.fill: parent; anchors.margins: 12; clip: true; contentWidth: contentItem.width; contentHeight: contentItem.height
        Item { id: contentItem; width: Math.max(viewport.width, scaled.width * root.uiScale); height: Math.max(viewport.height, scaled.height * root.uiScale)
        Item { id: scaled; width: root.designW; height: root.designH; anchors.centerIn: parent; scale: root.uiScale
            ColumnLayout { id: mainCol; anchors.fill: parent; spacing: 16
            // ===== CPU + GPU : как в макете =====
            GridLayout { Layout.fillWidth: true; Layout.preferredHeight: narrow ? 788 : 476; columns: narrow ? 1 : 2; columnSpacing: 16; rowSpacing: 16
                // CPU
                Rectangle { id: cpuCard; Layout.fillWidth: true; Layout.preferredHeight: narrow ? 200 : 250; color: card; radius: 18; border.color: "#493078"; border.width: 1
                    property real cpuLoadAnim: (Telemetry.cpuLoad || 0)
                    Behavior on cpuLoadAnim { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
                    ColumnLayout { anchors.fill: parent; anchors.margins: narrow ? 12 : 18; spacing: narrow ? 7 : 12
                        RowLayout {
                            // Иконка процессора: чип с ножками, в стиле дашборда
                            Item { width: 28; height: 28
                                Rectangle { anchors.fill: parent; radius: 7; color: "#2a244a"; border.color: "#493078"; border.width: 1 }
                                // ножки чипа - сверху/снизу/слева/справа
                                RowLayout { anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; anchors.topMargin: 2; anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 3
                                    Repeater { model: 3; Rectangle { Layout.fillWidth: true; height: 2; radius: 1; color: "#c084fc" } }
                                }
                                RowLayout { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; anchors.bottomMargin: 2; anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 3
                                    Repeater { model: 3; Rectangle { Layout.fillWidth: true; height: 2; radius: 1; color: "#c084fc" } }
                                }
                                ColumnLayout { anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.leftMargin: 2; anchors.topMargin: 6; anchors.bottomMargin: 6; spacing: 3
                                    Repeater { model: 3; Rectangle { Layout.fillHeight: true; width: 2; radius: 1; color: "#c084fc" } }
                                }
                                ColumnLayout { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.rightMargin: 2; anchors.topMargin: 6; anchors.bottomMargin: 6; spacing: 3
                                    Repeater { model: 3; Rectangle { Layout.fillHeight: true; width: 2; radius: 1; color: "#c084fc" } }
                                }
                                // корпус чипа + ядро
                                Rectangle { anchors.centerIn: parent; width: 15; height: 15; radius: 2; color: "#1e1430"; border.color: "#a855f7"; border.width: 1
                                    Rectangle { anchors.centerIn: parent; width: 7; height: 7; radius: 1; color: "#f472b6" }
                                }
                            }
                            Rectangle { width: 58; height: 26; radius: 13; color: "#2a244a"; border.color: "#493078"; border.width: 1
                                Text { anchors.centerIn: parent; text: "CPU"; color: "#c084fc"; font.pixelSize: 13; font.bold: true }
                            }
                            Item { Layout.fillWidth: true }
                            Text { text: "Ryzen 9 9955HX3D"; color: textSub; font.pixelSize: 11 }
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: "#2a2a3a" }
                        RowLayout { spacing: 16
                            // FAN - как в макете: корпус с винтами, толстые лепестки, ступица в центре колец
                            Item { Layout.preferredWidth: narrow ? 110 : 150; Layout.preferredHeight: narrow ? 110 : 150; Layout.alignment: Qt.AlignTop; width: narrow ? 110 : 150; height: narrow ? 110 : 150
                                Rectangle { anchors.fill: parent; radius: 18; color: "#0a0a0e"; border.color: "#2e2e3e"; border.width: 1 } Rectangle { x: 7; y: 7; width: 7; height: 7; radius: 3.5; color: "#050508"; border.color: "#343444"; border.width: 1 } Rectangle { x: parent.width - 14; y: 7; width: 7; height: 7; radius: 3.5; color: "#050508"; border.color: "#343444"; border.width: 1 } Rectangle { x: 7; y: parent.height - 14; width: 7; height: 7; radius: 3.5; color: "#050508"; border.color: "#343444"; border.width: 1 } Rectangle { x: parent.width - 14; y: parent.height - 14; width: 7; height: 7; radius: 3.5; color: "#050508"; border.color: "#343444"; border.width: 1 }
                                Rectangle { anchors.centerIn: parent; width: parent.width * 0.95; height: parent.height * 0.95; radius: parent.width * 0.475; color: "#0f0f14"; border.color: accent; border.width: 1.5; opacity: 0.85 }
                                // винты по диагонали как в макете
                                // лопасти - ТОЛСТЫЕ лепестки как в макете, а не ultra-slim
                                Canvas { id: cpuFanCanvas; anchors.fill: parent
                                    property real ang: 0
                                    onAngChanged: requestPaint()
                                    onPaint: {
                                        var ctx=getContext("2d"); ctx.reset(); var cx=width/2, cy=height/2; var s=width/150;
                                        ctx.fillStyle="#08080c"; ctx.beginPath(); ctx.arc(cx,cy,width*0.41,0,Math.PI*2); ctx.fill();
                                        ctx.save(); ctx.translate(cx,cy); ctx.scale(s,s); ctx.rotate(ang*Math.PI/180);
                                        for(var i=0;i<9;i++){
                                            ctx.save(); ctx.rotate(i*40*Math.PI/180);
                                            // СЕРП как в макете: тонкий у ступицы, кончик загнут ВЛЕВО (-Y), щели между лопастями видны
                                            var g=ctx.createLinearGradient(10,0,60,-18);
                                            g.addColorStop(0,"#5a1fb0"); g.addColorStop(0.55,"#9a5cff"); g.addColorStop(1,"#d9bfff");
                                            ctx.fillStyle=g;
                                            ctx.beginPath();
                                            ctx.moveTo(11,-5);
                                            ctx.bezierCurveTo(28,-9, 45,-16, 58,-22);
                                            ctx.bezierCurveTo(62,-24, 62,-18, 56,-14);
                                            ctx.bezierCurveTo(44,-6, 28,0, 11,3);
                                            ctx.bezierCurveTo(8,1, 8,-2, 11,-5);
                                            ctx.closePath(); ctx.fill();
                                            ctx.restore();
                                        }
                                        ctx.restore();
                                    }
                                }
                                Timer { interval: 16; running: true; repeat: true; onTriggered: cpuFanCanvas.ang += 3.5 + Telemetry.cpuFanPct/15 }
                                // ступица - статичная, в центре
                                Rectangle { anchors.centerIn: parent; width: 56; height: 56; radius: 28; color: "#08080c"; border.color: "#1e1e26"; border.width: 1.5
                                    ColumnLayout { anchors.centerIn: parent; spacing: 0
                                        Text { Layout.alignment: Qt.AlignHCenter; text: Telemetry.cpuFanPct + "%"; color: "white"; font.pixelSize: 22; font.bold: true }
                                        Text { Layout.alignment: Qt.AlignHCenter; text: "FAN"; color: "#8a8aa0"; font.pixelSize: 9; font.bold: true }
                                    }
                                }
                            }
                            // stats - как в макете: иконка + лейбл, значение справа, разделитель
                            ColumnLayout { Layout.fillWidth: true; spacing: 0
                                RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                    Text { text: "∿"; color: accent; font.pixelSize: 12 } Text { text: "LOAD"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((cpuCard.cpuLoadAnim / 100) * 12) ? "#a855f7" : "#2a2a3a" } } } Text { text: Math.round(cpuCard.cpuLoadAnim) + "%"; color: textMain; font.pixelSize: 12; font.bold: true }
                                }
                                Rectangle { Layout.fillWidth: true; height: 1; color: line }
                                RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                    Text { text: "◷"; color: accent; font.pixelSize: 12 } Text { text: "CLOCK"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((Telemetry.cpuFreq / 5500) * 12) ? "#a855f7" : "#2a2a3a" } } } Text { text: (Telemetry.cpuFreq/1000).toFixed(2) + " GHz"; color: textMain; font.pixelSize: 12; font.bold: true }
                                }
                                Rectangle { Layout.fillWidth: true; height: 1; color: line }
                                RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                    Text { text: "⚡"; color: accent; font.pixelSize: 12 } Text { text: "POWER"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((Telemetry.cpuPower / 170) * 12) ? "#a855f7" : "#2a2a3a" } } } Text { text: Telemetry.cpuPower.toFixed(0) + "W"; color: textMain; font.pixelSize: 12; font.bold: true }
                                }

                                Rectangle { Layout.fillWidth: true; height: 1; color: line }
                                RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                    Text { text: "🌡"; color: accent; font.pixelSize: 12 } Text { text: "TEMP"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((Telemetry.cpuTemp / 100) * 12) ? "#a855f7" : "#2a2a3a" } } } Text { text: Telemetry.cpuTemp + "°C"; color: textMain; font.pixelSize: 12; font.bold: true }
                                }                            }
                        }                    }
                }
                // GPU - зеркально CPU, cyan
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: narrow ? 200 : 250; color: card; radius: 18; border.color: "#11616b"; border.width: 1
                    ColumnLayout { anchors.fill: parent; anchors.margins: narrow ? 12 : 18; spacing: narrow ? 7 : 12
                        RowLayout {
                            // Иконка видеокарты: плата с чипом и вентилятором, в стиле дашборда (cyan)
                            Item { width: 28; height: 28
                                Rectangle { anchors.fill: parent; radius: 7; color: "#1e333a"; border.color: "#11616b"; border.width: 1 }
                                // плата
                                Rectangle { x: 4; y: 7; width: 20; height: 14; radius: 2; color: "#0e2a30"; border.color: "#20eaff"; border.width: 1; opacity: 0.9 }
                                // чип GPU
                                Rectangle { x: 7; y: 10; width: 7; height: 7; radius: 1; color: "#083a44"; border.color: "#3ad9f0"; border.width: 1
                                    Rectangle { anchors.centerIn: parent; width: 3; height: 3; radius: 1; color: "#20eaff" }
                                }
                                // вентилятор видеокарты - круг с лопастями
                                Rectangle { x: 17; y: 10; width: 8; height: 8; radius: 4; color: "#0e2a30"; border.color: "#20eaff"; border.width: 1
                                    Rectangle { anchors.centerIn: parent; width: 2; height: 2; radius: 1; color: "#a6f6ff" }
                                    Rectangle { x: 1; y: 3; width: 3; height: 1; color: "#3ad9f0"; rotation: 45 }
                                    Rectangle { x: 4; y: 1; width: 3; height: 1; color: "#3ad9f0"; rotation: -45 }
                                }
                                // золотой гребень PCIe внизу
                                RowLayout { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; anchors.bottomMargin: 2; anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 1
                                    Repeater { model: 5; Rectangle { Layout.fillWidth: true; height: 2; radius: 1; color: "#c9f8ff"; opacity: 0.9 } }
                                }
                            }
                            Rectangle { width: 58; height: 26; radius: 13; color: "#0f2a33"; border.color: "#1a4a5a"; border.width: 1
                                Text { anchors.centerIn: parent; text: "GPU"; color: "#20eaff"; font.pixelSize: 13; font.bold: true }
                            }
                            Item { Layout.fillWidth: true }
                            Text { text: "RTX 5090 Laptop 24GB"; color: textSub; font.pixelSize: 11 }
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: "#2a2a3a" }
                        RowLayout { spacing: 16
                            Item { Layout.preferredWidth: narrow ? 110 : 150; Layout.preferredHeight: narrow ? 110 : 150; Layout.alignment: Qt.AlignTop; width: narrow ? 110 : 150; height: narrow ? 110 : 150
                                Rectangle { anchors.fill: parent; radius: 18; color: "#0a0a0e"; border.color: "#2e2e3e"; border.width: 1 } Rectangle { x: 7; y: 7; width: 7; height: 7; radius: 3.5; color: "#050508"; border.color: "#343444"; border.width: 1 } Rectangle { x: parent.width - 14; y: 7; width: 7; height: 7; radius: 3.5; color: "#050508"; border.color: "#343444"; border.width: 1 } Rectangle { x: 7; y: parent.height - 14; width: 7; height: 7; radius: 3.5; color: "#050508"; border.color: "#343444"; border.width: 1 } Rectangle { x: parent.width - 14; y: parent.height - 14; width: 7; height: 7; radius: 3.5; color: "#050508"; border.color: "#343444"; border.width: 1 }
                                Rectangle { anchors.centerIn: parent; width: parent.width * 0.95; height: parent.height * 0.95; radius: parent.width * 0.475; color: "#0f0f14"; border.color: cyan; border.width: 1.5; opacity: 0.85 }
                                Canvas { id: gpuFanCanvas; anchors.fill: parent
                                    property real ang: 0
                                    onAngChanged: requestPaint()
                                    onPaint: {
                                        var ctx=getContext("2d"); ctx.reset(); var cx=width/2, cy=height/2; var s=width/150;
                                        ctx.fillStyle="#08080c"; ctx.beginPath(); ctx.arc(cx,cy,width*0.41,0,Math.PI*2); ctx.fill();
                                        ctx.save(); ctx.translate(cx,cy); ctx.scale(s,s); ctx.rotate(ang*Math.PI/180);
                                        for(var i=0;i<9;i++){
                                            ctx.save(); ctx.rotate(i*40*Math.PI/180);
                                            var g=ctx.createLinearGradient(10,0,60,-18);
                                            g.addColorStop(0,"#087a90"); g.addColorStop(0.55,"#2ad4ee"); g.addColorStop(1,"#c9f8ff");
                                            ctx.fillStyle=g;
                                            ctx.beginPath();
                                            ctx.moveTo(11,-5);
                                            ctx.bezierCurveTo(28,-9, 45,-16, 58,-22);
                                            ctx.bezierCurveTo(62,-24, 62,-18, 56,-14);
                                            ctx.bezierCurveTo(44,-6, 28,0, 11,3);
                                            ctx.bezierCurveTo(8,1, 8,-2, 11,-5);
                                            ctx.closePath(); ctx.fill();
                                            ctx.restore();
                                        }
                                        ctx.restore();
                                    }
                                }
                                Timer { interval: 16; running: true; repeat: true; onTriggered: gpuFanCanvas.ang += 3.0 + Telemetry.gpuFanPct/18 }
                                Rectangle { anchors.centerIn: parent; width: 56; height: 56; radius: 28; color: "#08080c"; border.color: "#1e1e26"; border.width: 1.5
                                    ColumnLayout { anchors.centerIn: parent; spacing: 0
                                        Text { Layout.alignment: Qt.AlignHCenter; text: Telemetry.gpuFanPct + "%"; color: "white"; font.pixelSize: 22; font.bold: true }
                                        Text { Layout.alignment: Qt.AlignHCenter; text: "FAN"; color: "#8a8aa0"; font.pixelSize: 9; font.bold: true }
                                    }
                                }
                            }
                            ColumnLayout { Layout.fillWidth: true; spacing: 0
                                RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                    Text { text: "∿"; color: cyan; font.pixelSize: 12 } Text { text: "LOAD"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round(((Telemetry.gpuLoad || 0) / 100) * 12) ? "#20eaff" : "#2a2a3a" } } } Text { text: Telemetry.gpuLoad + "%"; color: textMain; font.pixelSize: 12; font.bold: true }
                                }
                                RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                    Text { text: "◷"; color: cyan; font.pixelSize: 12 } Text { text: "CLOCK"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((Telemetry.gpuCoreFreq / 2500) * 12) ? "#20eaff" : "#2a2a3a" } } } Text { text: (Telemetry.gpuCoreFreq/1000).toFixed(2) + " GHz"; color: textMain; font.pixelSize: 12; font.bold: true }
                                }
                                Rectangle { Layout.fillWidth: true; height: 1; color: line }
                                RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                    Text { text: "⚡"; color: cyan; font.pixelSize: 12 } Text { text: "POWER"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((Telemetry.gpuPower / 175) * 12) ? "#20eaff" : "#2a2a3a" } } } Text { text: Telemetry.gpuPower.toFixed(0) + "W"; color: textMain; font.pixelSize: 12; font.bold: true }
                                }
                                Rectangle { Layout.fillWidth: true; height: 1; color: line }
                                RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                    Text { text: "◉"; color: cyan; font.pixelSize: 12 } Text { text: "VRAM"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((Telemetry.vramLoad / 24) * 12) ? "#20eaff" : "#2a2a3a" } } } Text { text: Telemetry.vramLoad + " / 24 GB"; color: textMain; font.pixelSize: 12; font.bold: true }
                                }

                                Rectangle { Layout.fillWidth: true; height: 1; color: line }
                                RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                    Text { text: "🌡"; color: cyan; font.pixelSize: 12 } Text { text: "TEMP"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((Telemetry.gpuTemp / 100) * 12) ? "#20eaff" : "#2a2a3a" } } } Text { text: Telemetry.gpuTemp + "°C"; color: textMain; font.pixelSize: 12; font.bold: true }
                                }                            }
                        }                    }
                }
                                // MEMORY - как на референсе: большая цифра Used/Total + % + сегментный бар, без дублей, без температур
                Rectangle { id: memCard; Layout.fillWidth: true; Layout.preferredHeight: narrow ? 170 : 210; color: card; radius: 18; border.color: "#652b59"; border.width: 1
                    // Правильный %: Used/Total. || ловит и undefined (старый main.cpp), и 0
                    property real usedGB: (Telemetry.memUsedGB || 8.40)
                    property real totalGB: (Telemetry.memTotalGB || 60.49)
                    property real usagePct: totalGB > 0 ? usedGB / totalGB * 100 : 14
                    property real freeGB: totalGB - usedGB
                    ColumnLayout { anchors.fill: parent; anchors.margins: 18; spacing: 10
                        // Header: иконка SO-DIMM + Memory
                        RowLayout { spacing: 10
                            Item { width: 22; height: 16
                                Rectangle { anchors.fill: parent; radius: 2; color: "#14141e"; border.color: "#a855f7"; border.width: 1 }
                                RowLayout { anchors.fill: parent; anchors.margins: 2; spacing: 1
                                    Repeater { model: 6; Rectangle { Layout.fillWidth: true; height: 4; radius: 1; color: "#c084fc" } }
                                }
                                RowLayout { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 2; spacing: 1
                                    Repeater { model: 8; Rectangle { Layout.fillWidth: true; height: 3; color: "#f472b6" } }
                                }
                            }
                            Rectangle { height: 26; width: 92; radius: 13; color: "#2a1a22"; border.color: "#652b59"; border.width: 1
                                Text { anchors.centerIn: parent; text: "Memory"; color: "#f472b6"; font.pixelSize: 14; font.bold: true }
                            }
                            Item { Layout.fillWidth: true }
                            RowLayout { spacing: 8
                                Text { text: "Kingston FURY"; color: textSub; font.pixelSize: 11 }
                                Rectangle { height: 24; width: 78; radius: 12; color: "#2a1a22"; border.color: "#4a2a3a"; border.width: 1
                                    Text { anchors.centerIn: parent; text: "6200 MT/s"; color: pink; font.pixelSize: 10; font.bold: true }
                                }
                            }
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: "#2a2a3a" }
                        // Большая цифра: Used / Total + % справа - как на референсе
                        RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 46
                            Text { text: memCard.usedGB.toFixed(2) + " GB"; color: "#7cc7ff"; font.pixelSize: 38; font.bold: true }
                            Text { text: " / " + memCard.totalGB.toFixed(2) + " GB"; color: textMain; font.pixelSize: 26; font.bold: true }
                            Item { Layout.fillWidth: true }
                            Text { text: Math.round(memCard.usagePct) + "%"; color: textMain; font.pixelSize: 26; font.bold: true }
                        }
                        Text { text: "DDR5 Dual Channel"; color: textSub; font.pixelSize: 11 }
                        // Сегментный бар как на референсе: 20 блоков
                        RowLayout { spacing: 4
                            Repeater { model: 20; Rectangle { Layout.fillWidth: true; height: 14; radius: 2; color: index < Math.round(memCard.usagePct / 100 * 20) ? "#7cc7ff" : "#2a2a3a" } }
                        }
                        Item { Layout.fillWidth: true; Layout.fillHeight: true }
                    }
                }
// BATTERY - под стать MEMORY: шапка + разделитель + большие цифры + сегментный бар, без кружка и дублей RATE/REMAIN/HEALTH
                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: narrow ? 170 : 210; color: card; radius: 18; border.color: "#155a4b"; border.width: 1
                    ColumnLayout { anchors.fill: parent; anchors.margins: narrow ? 12 : 18; spacing: narrow ? 7 : 14
                        // Header: иконка батареи + Battery
                        RowLayout { spacing: 10
                            Item { width: 26; height: 16
                                Rectangle { anchors.fill: parent; radius: 3; color: "#14141e"; border.color: "#21f0a5"; border.width: 1 }
                                Rectangle { x: 4; y: 3; width: 14; height: 10; radius: 1; color: "#21f0a5"; opacity: 0.85 }
                                Rectangle { x: 21; y: 5; width: 3; height: 6; radius: 1; color: "#21f0a5" }
                                Text { anchors.centerIn: parent; text: "⚡"; color: "#05070d"; font.pixelSize: 8; font.bold: true }
                            }
                            Rectangle { height: 26; width: 92; radius: 13; color: "#1a2a22"; border.color: "#155a4b"; border.width: 1
                                Text { anchors.centerIn: parent; text: "Battery"; color: "#21f0a5"; font.pixelSize: 14; font.bold: true }
                            }
                            Item { Layout.fillWidth: true }
                            RowLayout { spacing: 8
                                Text { text: (Telemetry.batStatus || "AC Connected • Not charging • Standard"); color: textSub; font.pixelSize: 11 }
                                Rectangle { height: 24; width: 82; radius: 12; color: "#1a2a22"; border.color: "#2a4a3a"; border.width: 1
                                    Text { anchors.centerIn: parent; text: "HEALTH 97%"; color: green; font.pixelSize: 10; font.bold: true }
                                }
                            }
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: "#2a2a3a" }
                        // Большая цифра: Charge / 100% + % справа - как в MEMORY
                        // Просто 95% - без запутывающего "/ 100%", 100% это всегда полный заряд
                        RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 46
                            Text { text: (Telemetry.batPct || 95) + "%"; color: "#21f0a5"; font.pixelSize: 38; font.bold: true }
                            Item { Layout.fillWidth: true }
                        }
                        RowLayout { Layout.fillWidth: true
                            Text { text: "Charge"; color: textSub; font.pixelSize: 11 }
                            Item { Layout.fillWidth: true }
                            Text { text: "Limit 80%"; color: textSub; font.pixelSize: 11 }
                        }
                        // Сегментный бар как в MEMORY: 20 блоков + метка лимита 80%
                        // 95% - текущий заряд, 80% - лимит из профиля зарядки, это разные числа
                        Item { Layout.fillWidth: true; Layout.preferredHeight: 22
                            RowLayout { anchors.fill: parent; spacing: 4
                                Repeater { model: 20; Rectangle { Layout.fillWidth: true; height: 14; radius: 2; color: index < Math.round((Telemetry.batPct || 95) / 100 * 20) ? "#21f0a5" : "#2a2a3a" } }
                            }
                            // Вертикальная метка лимита на 80% - 16-й блок из 20
                            Rectangle { x: parent.width * 0.80 - 1; y: -4; width: 2; height: 22; radius: 1; color: "#ff4f91" }
                        }

                        Item { Layout.fillWidth: true; Layout.fillHeight: true }
                    }
                }
            }
            // ===== HYDRO - в стиле CPU/GPU: шапка + вентилятор слева, PUMP / FAN с сегментными барами справа =====
            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: narrow ? 210 : 268; color: card; radius: 18; border.color: "#34306a"; border.width: 1
                ColumnLayout { anchors.fill: parent; anchors.margins: narrow ? 12 : 18; spacing: narrow ? 7 : 12
                    RowLayout { spacing: 10
                        // Иконка капли, в стиле дашборда
                        Item { width: 28; height: 28
                            Rectangle { anchors.fill: parent; radius: 7; color: "#1a2438"; border.color: "#34306a"; border.width: 1 }
                            Text { anchors.centerIn: parent; text: "💧"; font.pixelSize: 14 }
                        }
                        Rectangle { width: 68; height: 26; radius: 13; color: "#1e1a3a"; border.color: "#34306a"; border.width: 1
                            Text { anchors.centerIn: parent; text: "Hydro"; color: "#a5b4fc"; font.pixelSize: 13; font.bold: true }
                        }
                        Item { Layout.fillWidth: true }
                        Text { text: "OASIS Mk2-V4"; color: textSub; font.pixelSize: 11 }
                        Rectangle { height: 26; width: 92; radius: 13; color: "#1e2e24"; border.color: "#2a4a3a"; border.width: 1
                            RowLayout { anchors.centerIn: parent; spacing: 5
                                Rectangle { width: 7; height: 7; radius: 3.5; color: green }
                                Text { text: "Connected"; color: green; font.pixelSize: 11; font.bold: true }
                            }
                        }
                    }
                    Rectangle { Layout.fillWidth: true; height: 1; color: "#2a2a3a" }
                    RowLayout { spacing: 16
                        // OASIS - КВАДРАТ, БЕЗ вентилятора: внутри только переливающаяся вода
                        Item { width: narrow ? 110 : 150; height: narrow ? 110 : 150
                            // Квадратный корпус
                            Rectangle { anchors.fill: parent; radius: 12; color: "#06080f"; border.color: "#1a2a3a"; border.width: 1 }
                            // Вода внутри - перелив, волны, блик, пузырьки
                            Canvas { id: waterInside; anchors.fill: parent
                                property real phase: 0
                                onPhaseChanged: requestPaint()
                                onPaint: {
                                    var ctx=getContext("2d"); ctx.reset();
                                    var W=width, H=height, ph=phase;
                                    // Обрезка по скруглённому квадрату, чтобы вода не вылезла за корпус
                                    ctx.save();
                                    ctx.beginPath();
                                    var r=12, x0=3, y0=3, x1=W-3, y1=H-3;
                                    ctx.moveTo(x0+r, y0);
                                    ctx.lineTo(x1-r, y0); ctx.arcTo(x1, y0, x1, y0+r, r);
                                    ctx.lineTo(x1, y1-r); ctx.arcTo(x1, y1, x1-r, y1, r);
                                    ctx.lineTo(x0+r, y1); ctx.arcTo(x0, y1, x0, y1-r, r);
                                    ctx.lineTo(x0, y0+r); ctx.arcTo(x0, y0, x0+r, y0, r);
                                    ctx.closePath(); ctx.clip();
                                    // База - глубина: тёмно-синий сверху к бирюзовому внизу
                                    var bg=ctx.createLinearGradient(0,0,0,H);
                                    bg.addColorStop(0,"#06121f"); bg.addColorStop(0.5,"#0a2a3a"); bg.addColorStop(1,"#0e4a5a");
                                    ctx.fillStyle=bg; ctx.fillRect(0,0,W,H);
                                    // Перелив - бегущая диагональная полоса блика
                                    var sx = ((ph*40) % (W*2)) - W*0.5;
                                    var sh=ctx.createLinearGradient(sx,0,sx+70,H);
                                    sh.addColorStop(0,"rgba(124,199,255,0)");
                                    sh.addColorStop(0.5,"rgba(124,199,255,0.35)");
                                    sh.addColorStop(1,"rgba(124,199,255,0)");
                                    ctx.fillStyle=sh; ctx.fillRect(0,0,W,H);
                                    // Волны - 3 слоя, каждый со своей скоростью и амплитудой
                                    var layers=[{a:0.55,c:"#20eaff",amp:6,sp:1.0,y:0.42},{a:0.35,c:"#2a5aaa",amp:9,sp:0.6,y:0.62},{a:0.5,c:"#7cc7ff",amp:4,sp:1.6,y:0.78}];
                                    for(var li=0;li<3;li++){
                                        var L=layers[li];
                                        ctx.save();
                                        ctx.globalAlpha=L.a; ctx.fillStyle=L.c;
                                        ctx.beginPath();
                                        ctx.moveTo(0,H);
                                        for(var px=0;px<=W;px+=4){
                                            var yy=H*L.y + Math.sin(ph*L.sp*2 + px*0.08 + li*2.1)*L.amp;
                                            ctx.lineTo(px,yy);
                                        }
                                        ctx.lineTo(W,H); ctx.closePath(); ctx.fill();
                                        ctx.restore();
                                    }
                                    // Пузырьки поднимаются вверх, покачиваются
                                    for(var b=0;b<14;b++){
                                        var bx=12 + ((b*37)%(W-24));
                                        var by=H-8 - ((ph*22 + b*31) % (H-16));
                                        var wob=Math.sin(ph*2 + b*1.3)*2;
                                        ctx.save();
                                        ctx.globalAlpha=0.55 + (b%3)*0.12;
                                        ctx.strokeStyle="#a8e0ff"; ctx.lineWidth=1;
                                        ctx.beginPath(); ctx.arc(bx+wob, by, 1.2 + (b%4)*0.8, 0, Math.PI*2); ctx.stroke();
                                        // блик на пузырьке
                                        ctx.fillStyle="rgba(255,255,255,0.8)";
                                        ctx.beginPath(); ctx.arc(bx+wob-0.8, by-0.8, 0.5, 0, Math.PI*2); ctx.fill();
                                        ctx.restore();
                                    }
                                    // Верхний блик поверхности воды
                                    ctx.save();
                                    ctx.globalAlpha=0.25;
                                    ctx.fillStyle="#bfeaff";
                                    ctx.beginPath();
                                    for(var px2=0;px2<=W;px2+=4){
                                        var yy2=H*0.18 + Math.sin(ph*1.2 + px2*0.06)*3;
                                        if(px2===0) ctx.moveTo(px2,yy2); else ctx.lineTo(px2,yy2);
                                    }
                                    ctx.lineTo(W,0); ctx.lineTo(0,0); ctx.closePath(); ctx.fill();
                                    ctx.restore();
                                    ctx.restore();
                                }
                            }
                            Timer { interval: 30; running: true; repeat: true; onTriggered: waterInside.phase += 0.08 }
                            // Подпись на тёмной подложке, чтобы читалась поверх воды
                            Rectangle { anchors.bottom: parent.bottom; anchors.bottomMargin: 6; anchors.horizontalCenter: parent.horizontalCenter; width: 104; height: 20; radius: 10; color: "#06080f"; border.color: "#1a2a3a"; border.width: 1; opacity: 0.85
                                Text { anchors.centerIn: parent; text: "OASIS MK2-V4"; color: "#7cc7ff"; font.pixelSize: 8; font.letterSpacing: 2; font.bold: true }
                            }
                        }
                        ColumnLayout { Layout.fillWidth: true; spacing: 12
                            // PUMP - как LOAD в CPU: иконка + лейбл + сегментный бар + значение
                            RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                Text { text: "◎"; color: "#a5b4fc"; font.pixelSize: 12 } Text { text: "PUMP"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((pumpPct(Telemetry.waterPump) / 100) * 12) ? "#a5b4fc" : "#2a2a3a" } } } Text { text: pumpPct(Telemetry.waterPump) + "%"; color: textMain; font.pixelSize: 12; font.bold: true }
                            }
                            Rectangle { Layout.fillWidth: true; height: 1; color: line }
                            // FAN - как LOAD в CPU
                            RowLayout { Layout.fillWidth: true; Layout.preferredHeight: 28
                                Text { text: "✦"; color: "#a5b4fc"; font.pixelSize: 12 } Text { text: "FAN"; color: textSub; font.pixelSize: 11; font.bold: true } RowLayout { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 2; Repeater { model: 12; Rectangle { Layout.fillWidth: true; height: 6; radius: 2; color: index < Math.round((Telemetry.waterFan / 100) * 12) ? "#a5b4fc" : "#2a2a3a" } } } Text { text: Telemetry.waterFan + "%"; color: textMain; font.pixelSize: 12; font.bold: true }
                            }
                            Rectangle { Layout.fillWidth: true; height: 1; color: line }
                            Item { Layout.fillWidth: true; Layout.fillHeight: true }
                        }
                    }
                }
            }
            }
        }
        }
    }
}