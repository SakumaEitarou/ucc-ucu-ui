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
    readonly property int unit: Math.max(13, Math.min(72, Math.floor((root.width - 160) / 20.6)))
    readonly property int previewH: unit * 7 + 40
    property var kbRows: [
        [["ESC",0.95],["F1",0.95],["F2",0.95],["F3",0.95],["F4",0.95],["F5",0.95],["F6",0.95],["F7",0.95],["F8",0.95],["F9",0.95],["F10",0.95],["F11",0.95],["F12",0.95],["DRUCK",0.95],["EINFG",0.95],["ENTF",0.95],["POS1",0.95],["ENDE",0.95],["BILD\u2191",0.95],["BILD\u2193",0.95]],
        [["^",1],["1",1],["2",1],["3",1],["4",1],["5",1],["6",1],["7",1],["8",1],["9",1],["0",1],["\u00df",1],["\u00b4",1],["\u2190",2],["NUM",1],["/",1],["*",1],["-",1]],
        [["TAB",1.5],["Q",1],["W",1],["E",1],["R",1],["T",1],["Z",1],["U",1],["I",1],["O",1],["P",1],["\u00dc",1],["+",1],["ENTER",1.5,2],["7",1],["8",1],["9",1],["+",1,2]],
        [["CAPS",1.75],["A",1],["S",1],["D",1],["F",1],["G",1],["H",1],["J",1],["K",1],["L",1],["\u00d6",1],["\u00c4",1],["#",1],["",1.25],["4",1],["5",1],["6",1],["",1]],
        [["SHIFT",1.25],["<",1],["Y",1],["X",1],["C",1],["V",1],["B",1],["N",1],["M",1],[",",1],[".",1],["-",1],["SHIFT",2.75],["1",1],["2",1],["3",1],["ENTER",1,2]],
        [["STRG",1.25],["FN",1],["\u229e",1],["ALT",1],[" ",6.25],["ALT GR",1],["STRG",1.25],["",0.625],["\u2191",1],["",0.625],["0",2],[".",1],["",0.75]],
        [["",12.375],["\u2190",1],["\u2193",1],["\u2192",1]]
    ]
    // physical LED zone per key, probed on XMG NEO A25 (21 cols x 6 rows, bottom-up)
    property var kbZoneMap: [
        [105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124],
        [84,85,86,87,88,89,90,91,92,93,94,95,96,98,99,100,101,102],
        [63,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81],
        [42,44,45,46,47,48,49,50,51,52,53,54,55,-1,57,58,59,-1],
        [22,23,24,25,26,27,28,29,30,31,32,33,35,36,37,38,39],
        [0,2,3,4,7,10,12,-1,14,-1,16,17,-1],
        [-1,13,18,15]
    ]
    function keyZone(row, idx){ return kbZoneMap[row][idx] }
    property var palette: ["#00e63a","#7b2fff","#00e5cc","#ff2e88","#ffcc00","#ff2200","#ffffff"]

    // keyboard real state, loaded from uccd on open
    property string kbColor: "#38ff77"
    property int kbBrightPct: 14
    property int kbFrame: 0
    property string kbEffect: "Static"
    property real kbSpeed: 1.0
    property bool kbSyncLb: false
    property int kbDirection: 0
    property bool kbAutoOff: false
    property var kbEffectColors: []
    property bool kbPower: true
    property int kbRenaming: -1
    property bool kbPaintMode: false
    property bool kbZoneView: false
    property var lbProfiles: []
    property int lbActiveProfile: -1
    property var kbAppliedState: null
    property bool kbDirty: false
    property int kbProbeZone: -1
    property var kbKeyColors: []
    property real kbPhase: 0
    // light bar local slider value, synced from Telemetry when not dragging
    property int lbBright: Telemetry.lbBrightness
    property bool lbDragging: false

    function hex2(v){ var h = Math.round(v).toString(16); return h.length < 2 ? "0" + h : h }
    function rgbHex(r,g,b){ return "#" + hex2(r) + hex2(g) + hex2(b) }
    function parts(hex){ return [parseInt(hex.substr(1,2),16), parseInt(hex.substr(3,2),16), parseInt(hex.substr(5,2),16)] }
    readonly property string lbColor: rgbHex(Telemetry.lbRed, Telemetry.lbGreen, Telemetry.lbBlue)

    Component.onCompleted: {
        try {
            var states = JSON.parse(Telemetry.keyboardStatesJson())
            if (states.length > 0) {
                kbColor = rgbHex(states[0].red, states[0].green, states[0].blue)
                kbBrightPct = states[0].brightness <= 0 ? 0 : Math.max(1, Math.round((states[0].brightness - 6) / 44 * 100))
            }
        } catch(e) {}
        lbBright = Telemetry.lbBrightness
        try { lbProfiles = JSON.parse(Telemetry.loadLightingProfiles()) } catch(e) { lbProfiles = [] }
        try {
            var saved = JSON.parse(Telemetry.loadLightingState())
            if (saved && saved.color) { kbAppliedState = saved; applyLightingState(saved) }
            else kbAppliedState = captureLightingState()
        } catch(e) { kbAppliedState = captureLightingState() }
    }
    Component.onDestruction: { if (kbDirty && kbAppliedState) applyLightingState(kbAppliedState) }
    Connections {
        target: Telemetry
        function onUpdated(){ if (!root.lbDragging) root.lbBright = Telemetry.lbBrightness }
    }
    property real kbDitherAcc: 0
    function kbDither(level, phase){
        var step = 0.1
        var lo = Math.floor(level / step) * step
        var frac = (level - lo) / step
        if (frac <= 0.01) return lo
        var t = (kbFrame + (phase || 0)) * frac
        return lo + ((t - Math.floor(t)) < frac ? step : 0)
    }
    property var kbSnapLevels: [0, 7, 15, 24, 34, 44, 55, 66, 78, 90, 100]
    function kbSnap(pct){
        var best = kbSnapLevels[0]
        for (var i = 0; i < kbSnapLevels.length; i++)
            if (Math.abs(kbSnapLevels[i] - pct) < Math.abs(best - pct)) best = kbSnapLevels[i]
        return best
    }
    function kbStep(dir){
        var cur = kbSnap(kbBrightPct)
        var idx = kbSnapLevels.indexOf(cur)
        idx = Math.max(0, Math.min(kbSnapLevels.length - 1, idx + dir))
        kbBrightPct = kbSnapLevels[idx]
        if (kbEffect === "Static" || kbEffect === "Custom") { if (kbPaintMode) applyPaint(); else applyKb() } else pushEffect()
    }
    function kbLevel(){ return kbBrightPct <= 0 ? 0 : 0.05 + 0.95 * Math.pow(kbBrightPct / 100, 0.75) }


    function captureLightingState(){
        var paint = {}
        for (var i = 0; i < kbKeyColors.length; i++)
            if (kbKeyColors[i] !== undefined) paint[i] = kbKeyColors[i]
        return { color: kbColor, bright: kbBrightPct, effect: kbEffect, speed: kbSpeed,
                 paintMode: kbPaintMode, paint: paint, syncLb: kbSyncLb, direction: kbDirection, autoOff: kbAutoOff, effectColors: kbEffectColors,
                 lbColor: lbColor, lbBright: lbBright, activeProfile: lbActiveProfile }
    }
    function applyLightingState(prof){
        if (!prof || !prof.color) return
        kbColor = prof.color; kbBrightPct = prof.bright; kbEffect = prof.effect
        kbSpeed = prof.speed; kbSyncLb = prof.syncLb; kbPaintMode = prof.paintMode
        kbDirection = prof.direction !== undefined ? prof.direction : 0
        kbAutoOff = prof.autoOff !== undefined ? prof.autoOff : false
        kbEffectColors = prof.effectColors !== undefined ? prof.effectColors : []
        if (prof.activeProfile !== undefined) lbActiveProfile = prof.activeProfile
        var arr = []
        for (var z in prof.paint) arr[parseInt(z)] = prof.paint[z]
        kbKeyColors = arr
        lbBright = prof.lbBright
        applyLb(prof.lbColor, prof.lbBright)
        if (kbEffect === "Static" || kbEffect === "Custom") { pushEffect(); if (kbPaintMode) applyPaint(); else applyKb() } else pushEffect()
    }
    function lightingStateKey(s){
        if (!s) return ""
        return JSON.stringify({color:s.color, bright:s.bright, effect:s.effect, speed:s.speed,
                               paintMode:s.paintMode, paint:s.paint, syncLb:s.syncLb, direction:s.direction, autoOff:s.autoOff, effectColors:s.effectColors})
    }
    function confirmLightingState(){
        kbAppliedState = captureLightingState()
        Telemetry.saveLightingState(JSON.stringify(kbAppliedState))
        kbDirty = false
    }
    Timer { interval: 300; repeat: true; running: true
        onTriggered: root.kbDirty = root.kbAppliedState !== null &&
            root.lightingStateKey(root.captureLightingState()) !== root.lightingStateKey(root.kbAppliedState) }
    function saveLightingProfile(){
        var paint = {}
        for (var i = 0; i < kbKeyColors.length; i++)
            if (kbKeyColors[i] !== undefined) paint[i] = kbKeyColors[i]
        var prof = { name: "Profile " + (lbProfiles.length + 1), color: kbColor,
                     bright: kbBrightPct, effect: kbEffect, speed: kbSpeed,
                     paintMode: kbPaintMode, paint: paint, syncLb: kbSyncLb, direction: kbDirection, autoOff: kbAutoOff, effectColors: kbEffectColors,
                     lbColor: lbColor, lbBright: lbBright }
        var copy = lbProfiles.slice(); copy.push(prof); lbProfiles = copy
        lbActiveProfile = copy.length - 1
        Telemetry.saveLightingProfiles(JSON.stringify(lbProfiles))
    }
    function applyLightingProfile(idx){
        var prof = lbProfiles[idx]
        if (!prof) return
        lbActiveProfile = idx
        kbColor = prof.color; kbBrightPct = prof.bright; kbEffect = prof.effect
        kbSpeed = prof.speed; kbSyncLb = prof.syncLb; kbPaintMode = prof.paintMode
        kbDirection = prof.direction !== undefined ? prof.direction : 0
        kbAutoOff = prof.autoOff !== undefined ? prof.autoOff : false
        kbEffectColors = prof.effectColors !== undefined ? prof.effectColors : []
        var arr = []
        for (var z in prof.paint) arr[parseInt(z)] = prof.paint[z]
        kbKeyColors = arr
        lbBright = prof.lbBright
        applyLb(prof.lbColor, prof.lbBright)
        if (kbEffect === "Static" || kbEffect === "Custom") { pushEffect(); if (kbPaintMode) applyPaint(); else applyKb() } else pushEffect()
    }
    function renameLightingProfile(idx, name){
        if (!name || name.trim() === "") { kbRenaming = -1; return }
        var copy = lbProfiles.slice()
        var prof = copy[idx]
        prof.name = name.trim()
        copy[idx] = prof
        lbProfiles = copy
        kbRenaming = -1
        Telemetry.saveLightingProfiles(JSON.stringify(lbProfiles))
    }
    function deleteLightingProfile(idx){
        var copy = lbProfiles.slice(); copy.splice(idx, 1); lbProfiles = copy
        if (lbActiveProfile === idx) lbActiveProfile = -1
        Telemetry.saveLightingProfiles(JSON.stringify(lbProfiles))
    }

    function setKbPower(on){
        kbPower = on
        if (!on) {
            Telemetry.setKeyboardEffect(JSON.stringify({ effect: "Static", speed: kbSpeed,
                red: 0, green: 0, blue: 0, level: 0, syncLightBar: false,
                direction: kbDirection, autoOffUnplugged: kbAutoOff, colors: [], transient: true }))
            Telemetry.setKeyboardAll(0, 0, 0, 0)
        } else {
            if (kbBrightPct === 0) kbBrightPct = 50
            if (kbEffect === "Static" || kbEffect === "Custom") { pushEffect(); if (kbPaintMode) applyPaint(); else applyKb() }
            else pushEffect()
        }
    }
    function pushEffect(){
        var p = parts(kbColor)
        var cols = []
        for (var i = 0; i < kbEffectColors.length; i++) cols.push(parts(kbEffectColors[i]))
        Telemetry.setKeyboardEffect(JSON.stringify({ effect: kbEffect === "Custom" ? "Static" : kbEffect, speed: kbSpeed,
            red: p[0], green: p[1], blue: p[2], level: kbLevel(), syncLightBar: kbSyncLb, direction: kbDirection, autoOffUnplugged: kbAutoOff, colors: cols }))
    }
    function applyKb(){
        var p = parts(kbColor)
        var lv = kbLevel()
        Telemetry.setKeyboardAll(kbBrightPct <= 0 ? 0 : 50, p[0] * lv, p[1] * lv, p[2] * lv)
    }
    function keyCount(){
        var n = 0
        for (var r = 0; r < kbRows.length; r++)
            for (var i = 0; i < kbRows[r].length; i++)
                if (kbRows[r][i][0] !== "") n++
        return n
    }
    function keyIndex(row, idx){
        var n = 0
        for (var r = 0; r < row; r++)
            for (var i = 0; i < kbRows[r].length; i++)
                if (kbRows[r][i][0] !== "") n++
        for (var j = 0; j < idx; j++)
            if (kbRows[row][j][0] !== "") n++
        return n
    }
    function keyColor(row, idx){
        var z = keyZone(row, idx)
        var c = z >= 0 ? kbKeyColors[z] : undefined
        return c !== undefined ? c : kbColor
    }

    function probeZone(z){
        kbProbeZone = Math.max(0, Math.min(125, z))
        var arr = []
        for (var i = 0; i < 126; i++) arr.push(i === kbProbeZone ? [0,255,60] : [0,0,0])
        Telemetry.setKeyboardZones(JSON.stringify(arr), 40)
    }
    function applyPaint(){
        var arr = []
        for (var i = 0; i < 126; i++) {
            var c = kbKeyColors[i] !== undefined ? kbKeyColors[i] : "#000000"
            var pc = parts(c)
            arr.push([pc[0] * kbLevel(), pc[1] * kbLevel(), pc[2] * kbLevel()])
        }
        Telemetry.setKeyboardZones(JSON.stringify(arr), kbBrightPct <= 0 ? 0 : 50)
    }
    function paintZone(z, erase){
        var copy = kbKeyColors.slice()
        if (erase) delete copy[z]; else copy[z] = kbColor
        kbKeyColors = copy
        applyPaint()
    }
    function fillAllZones(){
        var copy = []
        for (var i = 0; i < 126; i++) copy[i] = kbColor
        kbKeyColors = copy
        applyPaint()
    }
    function setColorComponent(idx, val){
        var p = parts(kbColor)
        p[idx] = Math.max(0, Math.min(255, Math.round(val)))
        kbColor = rgbHex(p[0], p[1], p[2])
    }
    function paintKey(row, idx, erase){
        var z = keyZone(row, idx)
        if (z < 0) return
        var copy = kbKeyColors.slice()
        if (erase) delete copy[z]; else copy[z] = kbColor
        kbKeyColors = copy
        applyPaint()
    }
    function hsv(h, sat, val){
        var i = Math.floor(h * 6), f = h * 6 - i
        var p = val * (1 - sat), q = val * (1 - f * sat), t = val * (1 - (1 - f) * sat)
        var r, g, b
        switch (i % 6) {
        case 0: r = val; g = t; b = p; break
        case 1: r = q; g = val; b = p; break
        case 2: r = p; g = val; b = t; break
        case 3: r = p; g = q; b = val; break
        case 4: r = t; g = p; b = val; break
        default: r = val; g = p; b = q
        }
        return [r * 255, g * 255, b * 255]
    }
    Timer { interval: 16; repeat: true; running: false
        onTriggered: {
            root.kbFrame++; root.kbPhase = (root.kbPhase + 0.006 * root.kbSpeed) % 1
            var bright = 50
            var lv = 0.05 + 0.95 * Math.pow(root.kbBrightPct / 100, 0.75)
            if (root.kbEffect === "Breathing" || root.kbEffect === "Rainbow") {
                var col, br = bright
                if (root.kbEffect === "Breathing") {
                    var base = root.parts(root.kbColor)
                    var f = Math.pow(0.5 + 0.5 * Math.sin(root.kbPhase * Math.PI * 2), 2.2)
                    col = [base[0] * f * lv, base[1] * f * lv, base[2] * f * lv]
                } else {
                    var hc = root.hsv(root.kbPhase, 1, 1); col = [hc[0] * lv, hc[1] * lv, hc[2] * lv]
                }
                var all = []
                for (var j = 0; j < 126; j++) all.push(col)
                Telemetry.setKeyboardZones(JSON.stringify(all), br)
                if (root.kbSyncLb) Telemetry.setLightBar(100, col[0], col[1], col[2])
            } else if (root.kbEffect === "Wave") {
                var arr = []
                for (var i = 0; i < 126; i++) { var wc = root.hsv((root.kbPhase + (i % 21) / 21) % 1, 1, 1); arr.push([wc[0] * lv, wc[1] * lv, wc[2] * lv]) }
                Telemetry.setKeyboardZones(JSON.stringify(arr), bright)
                if (root.kbSyncLb) { var lc = root.hsv(root.kbPhase, 1, 1); Telemetry.setLightBar(100, lc[0], lc[1], lc[2]) }
            }
        }
    }
    function applyLb(colorHex, brightness){
        var p = parts(colorHex)
        Telemetry.setLightBar(brightness, p[0], p[1], p[2])
    }

    Flickable {
        anchors.fill: parent
        anchors.margins: 16
        contentHeight: col.implicitHeight
        clip: true
        ColumnLayout {
            id: col
            width: parent.width
            x: (parent.width - width) / 2
            spacing: 14
            Text { text: "Keyboard"; color: textMain; font.pixelSize: 22; font.bold: true }
            Text { text: "Per-key RGB keyboard, front light bar and quick controls • XMG NEO A25"; color: textSub; font.pixelSize: 11 }

            GridLayout { columns: 1; Layout.fillWidth: true
                // Keyboard
                Rectangle { Layout.fillWidth: true; implicitHeight: kbCol.implicitHeight + 28; color: card; radius: 16; border.color: cardBorder; border.width: 1
                    ColumnLayout { id: kbCol; anchors.fill: parent; anchors.margins: 14; spacing: 12
                        RowLayout { Layout.fillWidth: true; Text { text: "KEYBOARD"; color: textSub; font.pixelSize: 10; font.bold: true }
                            Item { Layout.fillWidth: true }
                            Text { text: "126 zones • static"; color: textSub; font.pixelSize: 10 } }
                        RowLayout { Layout.fillWidth: true; spacing: 10
                            Text { text: "Keyboard Backlight"; color: textMain; font.pixelSize: 13; font.bold: true }
                            Item { Layout.fillWidth: true }
                            Rectangle { width: 44; height: 24; radius: 12; color: kbPower ? accent : "#2a2a3a"
                                Rectangle { x: kbPower ? 22 : 2; y: 2; width: 20; height: 20; radius: 10; color: "white"
                                    Behavior on x { NumberAnimation { duration: 140 } } }
                                MouseArea { anchors.fill: parent; onClicked: setKbPower(!kbPower) } }
                        }
                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: previewH; color: "#0f0f14"; radius: 10
                            Rectangle { anchors.centerIn: parent; radius: 10; color: "#0d0d14"; border.color: "#262633"; border.width: 1
                                width: 19 * unit + 74; height: 6.72 * unit + 38
                            Column { anchors.centerIn: parent; spacing: 3
                                Repeater { model: kbRows
                                    Row { spacing: 3; height: rowIdx === 0 ? unit * 0.72 : unit; z: 6 - rowIdx
                                        property var rowKeys: modelData
                                        property int rowIdx: index
                                        Repeater { model: rowKeys
                                            Rectangle {
                                                width: Math.round(unit * modelData[1]) + Math.round((modelData[1] - 1) * 3)
                                                height: modelData[2] ? unit * modelData[2] + 3 * (modelData[2] - 1) : (rowIdx === 0 ? unit * 0.72 : unit)
                                                radius: 4
                                                color: modelData[0] === "" ? "transparent" : Qt.darker(keyColor(rowIdx, index), 3.2)
                                                border.color: modelData[0] === "" ? "transparent" : keyColor(rowIdx, index)
                                                border.width: 1
                                                opacity: modelData[0] === "" ? 0 : 0.35 + kbBrightPct / 100 * 0.65
                                                Text { anchors.centerIn: parent; text: modelData[0]; color: keyColor(rowIdx, index)
                                                       font.pixelSize: Math.max(5, Math.round(unit * (modelData[0].length > 3 ? 0.24 : 0.36))); font.bold: true }
                                                MouseArea { anchors.fill: parent; enabled: kbPaintMode && modelData[0] !== ""
                                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                                    onClicked: (mouse) => paintKey(rowIdx, index, mouse.button === Qt.RightButton) }
                                            }
                                        }
                                    }
                                }
                            }
                            }
                        }
                        Rectangle { Layout.fillWidth: true; visible: kbPaintMode && kbZoneView
                            implicitHeight: 6 * 27 + 12; color: "#0f0f14"; radius: 10
                            Grid { anchors.centerIn: parent; columns: 21; spacing: 3
                                Repeater { model: 126
                                    Rectangle { width: 24; height: 24; radius: 4
                                        color: kbKeyColors[index] !== undefined ? kbKeyColors[index] : "#1a1a24"
                                        border.color: "#2c2c3c"; border.width: 1
                                        Text { anchors.centerIn: parent; text: index; color: "#888899"; font.pixelSize: 7 }
                                        MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
                                            onClicked: (mouse) => paintZone(index, mouse.button === Qt.RightButton) } }
                                }
                            }
                        }
                        RowLayout { Layout.fillWidth: true; visible: kbPower; spacing: 8
                            Repeater { model: palette
                                Rectangle { width: 30; height: 30; radius: 15; color: modelData; border.color: kbColor===modelData?"white":"transparent"; border.width: 2
                                    MouseArea { anchors.fill: parent; onClicked: { kbColor = modelData; if (!kbPaintMode) { kbKeyColors = []; if (kbEffect === "Static") applyKb(); else pushEffect() } } } }
                            }
                            Item { Layout.fillWidth: true }
                            Rectangle { width: 74; height: 30; radius: 8; color: "#252530"
                                Text { anchors.centerIn: parent; text: "Off"; color: textSub; font.pixelSize: 11 }
                                MouseArea { anchors.fill: parent; onClicked: { kbEffect = "Static"; kbBrightPct = 0; applyKb() } } }
                        }
                        RowLayout { Layout.fillWidth: true; visible: kbPower; spacing: 12
                            Text { text: "Brightness"; color: textSub; font.pixelSize: 11 }
                            Rectangle { id: kbTrack; Layout.fillWidth: true; height: 6; radius: 3; color: "#2a2a3a"
                                focus: true
                                border.color: activeFocus ? accent : "transparent"; border.width: 1
                                Keys.onLeftPressed: kbStep(-1)
                                Keys.onRightPressed: kbStep(1)
                                Keys.onPressed: (event) => {
                                    if (event.key === Qt.Key_PageDown) { kbStep(-3); event.accepted = true }
                                    else if (event.key === Qt.Key_PageUp) { kbStep(3); event.accepted = true }
                                }
                                Rectangle { width: parent.width*kbBrightPct/100; height: parent.height; radius: 3; color: kbColor }
                                Rectangle { x: parent.width*kbBrightPct/100 - 8; y: -5; width: 16; height: 16; radius: 8; color: "white"; border.color: accent; border.width: 2 }
                                MouseArea { anchors.fill: parent; anchors.margins: -14; preventStealing: true
                                    function setFromX(mx){ kbBrightPct = kbSnap(Math.round(Math.max(0, Math.min(1, mx / kbTrack.width)) * 100)) }
                                    onPressed: { kbTrack.forceActiveFocus(); setFromX(mouse.x) }
                                    onPositionChanged: if (pressed) setFromX(mouse.x)
                                    onReleased: (kbEffect === "Static" || kbEffect === "Custom") ? (kbPaintMode ? applyPaint() : applyKb()) : pushEffect() }
                            }
                            Rectangle { width: 48; height: 22; radius: 6; color: "#2a2a40"
                                Text { anchors.centerIn: parent; text: kbBrightPct + "%"; color: "white"; font.bold: true; font.pixelSize: 11 } }
                        }
                        RowLayout { Layout.fillWidth: true; visible: kbPower; spacing: 8
                            Repeater { model: ["Static", "Breathing", "Rainbow", "Wave", "Ripple", "Aurora", "Reactive", "Key Ripple", "Custom"]
                                Rectangle { Layout.fillWidth: true; height: 32; radius: 8
                                    color: kbEffect === modelData ? accent : "#252530"
                                    Text { anchors.centerIn: parent; text: modelData; color: kbEffect === modelData ? "white" : textSub; font.pixelSize: 11; font.bold: kbEffect === modelData }
                                    MouseArea { anchors.fill: parent; onClicked: { kbEffect = modelData; if (modelData === "Custom") { kbPaintMode = true; if (kbBrightPct === 0) kbBrightPct = 50; pushEffect(); applyPaint() } else if (modelData === "Static") { kbPaintMode = false; pushEffect(); applyKb() } else { kbPaintMode = false; if (kbBrightPct === 0) kbBrightPct = 100; pushEffect() } } } }
                            }
                        }
                        RowLayout { Layout.fillWidth: true; spacing: 8
                            visible: kbPower && (kbEffect === "Wave" || kbEffect === "Breathing" || kbEffect === "Rainbow")
                            Text { text: "Effect colors"; color: textMain; font.pixelSize: 12 }
                            Repeater { model: kbEffectColors
                                Rectangle { width: 26; height: 26; radius: 13; color: modelData
                                    border.color: "white"; border.width: 1
                                    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        onClicked: (mouse) => {
                                            if (mouse.button === Qt.RightButton) {
                                                var copy = kbEffectColors.slice(); copy.splice(index, 1)
                                                kbEffectColors = copy; pushEffect()
                                            } else kbColor = modelData
                                        } } }
                            }
                            Rectangle { width: 26; height: 26; radius: 13; color: "#252530"
                                border.color: cardBorder; border.width: 1; visible: kbEffectColors.length < 7
                                Text { anchors.centerIn: parent; text: "+"; color: textMain; font.pixelSize: 14 }
                                MouseArea { anchors.fill: parent; onClicked: {
                                    var copy = kbEffectColors.slice(); copy.push(kbColor)
                                    kbEffectColors = copy; pushEffect() } } }
                            Text { text: kbEffectColors.length >= 2 ? "gradient on, right click removes" : "add 2+ colors for gradient"
                                   color: textSub; font.pixelSize: 11 }
                        }
                                                Rectangle { Layout.fillWidth: true; implicitHeight: 64; radius: 12; color: "#1e1e2a"; visible: kbPower
                            RowLayout { anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 10
                            ColumnLayout { spacing: 2
                                Text { text: "Fn Lock"; color: textMain; font.pixelSize: 13 }
                                Text { text: "F1-F12 without Fn"; color: textSub; font.pixelSize: 11 } }
                            Item { Layout.fillWidth: true }
                            Text { text: Telemetry.fnLock ? "On" : "Off"; color: textSub; font.pixelSize: 11 }
                            Rectangle { width: 44; height: 24; radius: 12; color: Telemetry.fnLock ? accent : "#2a2a3a"
                                Rectangle { x: Telemetry.fnLock ? 22 : 2; y: 2; width: 20; height: 20; radius: 10; color: "white"
                                    Behavior on x { NumberAnimation { duration: 140 } } }
                                MouseArea { anchors.fill: parent; onClicked: Telemetry.setFnLock(!Telemetry.fnLock) } }
                        } }

                                                Rectangle { Layout.fillWidth: true; implicitHeight: 64; radius: 12; color: "#1e1e2a"; visible: kbPower
                            RowLayout { anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 12
                            Text { text: "Effect speed"; color: textMain; font.pixelSize: 12 }
                            Rectangle { id: spdTrack; Layout.fillWidth: true; height: 6; radius: 3; color: "#2a2a3a"
                                Rectangle { width: parent.width * (kbSpeed - 0.25) / 2.75; height: parent.height; radius: 3; color: accent }
                                Rectangle { x: parent.width * (kbSpeed - 0.25) / 2.75 - 8; y: -5; width: 16; height: 16; radius: 8; color: "white"; border.color: accent; border.width: 2 }
                                MouseArea { anchors.fill: parent; anchors.margins: -14; preventStealing: true
                                    function setFromX(mx){ kbSpeed = Math.round((0.25 + Math.max(0, Math.min(1, mx / spdTrack.width)) * 2.75) * 20) / 20 }
                                    onPressed: setFromX(mouse.x)
                                    onPositionChanged: if (pressed) setFromX(mouse.x)
                                    onReleased: pushEffect() }
                            }
                            Rectangle { width: 56; height: 22; radius: 6; color: "#2a2a40"
                                Text { anchors.centerIn: parent; text: kbSpeed.toFixed(2) + "x"; color: "white"; font.bold: true; font.pixelSize: 11 } }
                        } }
                        RowLayout { Layout.fillWidth: true; spacing: 8; visible: kbPower && (kbEffect === "Wave")
                            Text { text: "Direction"; color: textMain; font.pixelSize: 12 }
                            Repeater { model: ["\u2190", "\u2192", "\u2191", "\u2193", "\u2198", "\u2199"]
                                Rectangle { width: 36; height: 28; radius: 8
                                    color: kbDirection === index ? accent : "#252530"
                                    border.color: cardBorder; border.width: 1
                                    Text { anchors.centerIn: parent; text: modelData
                                           color: kbDirection === index ? "white" : textSub; font.pixelSize: 14 }
                                    MouseArea { anchors.fill: parent; onClicked: { kbDirection = index; pushEffect() } } }
                            }
                        }
                                                Rectangle { Layout.fillWidth: true; implicitHeight: 64; radius: 12; color: "#1e1e2a"; visible: kbPower
                            RowLayout { anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 10
                            ColumnLayout { spacing: 2
                                Text { text: "Sync light bar"; color: textMain; font.pixelSize: 13 }
                                Text { text: "Light bar follows the effect color"; color: textSub; font.pixelSize: 11 } }
                            Item { Layout.fillWidth: true }
                            Text { text: kbSyncLb ? "On" : "Off"; color: textSub; font.pixelSize: 11 }
                            Rectangle { width: 44; height: 24; radius: 12; color: kbSyncLb ? accent : "#2a2a3a"
                                Rectangle { x: kbSyncLb ? 22 : 2; y: 2; width: 20; height: 20; radius: 10; color: "white"
                                    Behavior on x { NumberAnimation { duration: 140 } } }
                                MouseArea { anchors.fill: parent; onClicked: { kbSyncLb = !kbSyncLb; pushEffect() } } }
                        } }

                                                Rectangle { Layout.fillWidth: true; implicitHeight: 64; radius: 12; color: "#1e1e2a"; visible: kbPower
                            RowLayout { anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 10
                            ColumnLayout { spacing: 2
                                Text { text: "Auto off on battery"; color: textMain; font.pixelSize: 13 }
                                Text { text: "Turn lighting off when unplugged"; color: textSub; font.pixelSize: 11 } }
                            Item { Layout.fillWidth: true }
                            Text { text: kbAutoOff ? "On" : "Off"; color: textSub; font.pixelSize: 11 }
                            Rectangle { width: 44; height: 24; radius: 12; color: kbAutoOff ? accent : "#2a2a3a"
                                Rectangle { x: kbAutoOff ? 22 : 2; y: 2; width: 20; height: 20; radius: 10; color: "white"
                                    Behavior on x { NumberAnimation { duration: 140 } } }
                                MouseArea { anchors.fill: parent; onClicked: { kbAutoOff = !kbAutoOff; pushEffect() } } }
                        } }
                                                Rectangle { Layout.fillWidth: true; implicitHeight: 64; radius: 12; color: "#1e1e2a"; visible: kbPower
                            RowLayout { anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 8
                            Text { text: "Profiles"; color: textMain; font.pixelSize: 12 }
                            Repeater { model: lbProfiles
                                Rectangle { height: 28; radius: 8; width: chipLabel.implicitWidth + 22
                                    color: lbActiveProfile === index ? accent : "#252530"
                                    border.color: modelData.color; border.width: 2
                                    Text { id: chipLabel; anchors.centerIn: parent; text: modelData.name
                                           visible: kbRenaming !== index
                                           color: lbActiveProfile === index ? "white" : textSub; font.pixelSize: 11 }
                                    TextInput { id: chipEdit; anchors.centerIn: parent; width: 90
                                        visible: kbRenaming === index
                                        text: modelData.name; color: "white"; font.pixelSize: 11
                                        horizontalAlignment: TextInput.AlignHCenter
                                        onVisibleChanged: if (visible) { forceActiveFocus(); selectAll() }
                                        onAccepted: renameLightingProfile(index, text)
                                        Keys.onEscapePressed: kbRenaming = -1 }
                                    MouseArea { anchors.fill: parent; enabled: kbRenaming !== index
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        onClicked: (mouse) => mouse.button === Qt.RightButton ? deleteLightingProfile(index) : applyLightingProfile(index)
                                        onDoubleClicked: kbRenaming = index } } }
                            Rectangle { width: 64; height: 28; radius: 8; color: "#252530"; border.color: cardBorder; border.width: 1
                                Text { anchors.centerIn: parent; text: "+ Save"; color: textMain; font.pixelSize: 11 }
                                MouseArea { anchors.fill: parent; onClicked: saveLightingProfile() } }
                            Rectangle { width: 64; height: 28; radius: 8; color: kbDirty ? accent : "#252530"
                                Text { anchors.centerIn: parent; text: "Apply"; color: kbDirty ? "white" : textSub; font.pixelSize: 11; font.bold: kbDirty }
                                MouseArea { anchors.fill: parent; enabled: kbDirty; onClicked: confirmLightingState() } }
                            Rectangle { width: 64; height: 28; radius: 8; color: "#252530"; visible: kbDirty
                                Text { anchors.centerIn: parent; text: "Revert"; color: textSub; font.pixelSize: 11 }
                                MouseArea { anchors.fill: parent; onClicked: applyLightingState(kbAppliedState) } }
                            Item { Layout.fillWidth: true }
                        } }

                                                Rectangle { Layout.fillWidth: true; implicitHeight: 64; radius: 12; color: "#1e1e2a"; visible: kbPower
                            RowLayout { anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 10
                            ColumnLayout { spacing: 2
                                Text { text: "Paint keys"; color: textMain; font.pixelSize: 13 }
                                Text { text: "Click keys in the preview to paint them with the palette color"; color: textSub; font.pixelSize: 11 } }
                            Item { Layout.fillWidth: true }
                            Text { text: kbPaintMode ? "On" : "Off"; color: textSub; font.pixelSize: 11 }
                            Rectangle { width: 44; height: 24; radius: 12; color: kbPaintMode ? accent : "#2a2a3a"
                                Rectangle { x: kbPaintMode ? 22 : 2; y: 2; width: 20; height: 20; radius: 10; color: "white"
                                    Behavior on x { NumberAnimation { duration: 140 } } }
                                MouseArea { anchors.fill: parent; onClicked: { kbPaintMode = !kbPaintMode; if (kbPaintMode) { kbEffect = "Static"; if (kbBrightPct === 0) kbBrightPct = 50 } } } }
                            Rectangle { width: 74; height: 30; radius: 8; color: "#252530"
                                Text { anchors.centerIn: parent; text: "Clear"; color: textSub; font.pixelSize: 11 }
                                MouseArea { anchors.fill: parent; onClicked: { kbKeyColors = []; if (kbPaintMode) applyPaint(); else applyKb() } } }
                        } }
                        RowLayout { Layout.fillWidth: true; spacing: 14; visible: kbPower && (kbPaintMode)
                            Rectangle { width: 34; height: 34; radius: 8; color: kbColor; border.color: "white"; border.width: 1 }
                            Text { text: kbColor; color: textMain; font.pixelSize: 12; font.family: "monospace" }
                            Repeater { model: ["R", "G", "B"]
                                RowLayout { Layout.fillWidth: true; spacing: 6
                                    Text { text: modelData; color: textSub; font.pixelSize: 11; font.bold: true }
                                    Rectangle { id: rgbTrack; width: 130; height: 6; radius: 3; color: "#2a2a3a"
                                        Rectangle { width: parent.width * parts(kbColor)[index] / 255; height: parent.height; radius: 3
                                            color: index === 0 ? "#ff4444" : (index === 1 ? "#44dd66" : "#4488ff") }
                                        MouseArea { anchors.fill: parent; anchors.margins: -12; preventStealing: true
                                            function setFromX(mx){ setColorComponent(index, Math.max(0, Math.min(1, mx / rgbTrack.width)) * 255) }
                                            onPressed: setFromX(mouse.x)
                                            onPositionChanged: if (pressed) setFromX(mouse.x) } }
                                    Text { text: parts(kbColor)[index]; color: textSub; font.pixelSize: 11; width: 26 }
                                }
                            }
                        }
                        RowLayout { Layout.fillWidth: true; spacing: 8; visible: kbPower && (kbPaintMode)
                            Rectangle { width: 90; height: 30; radius: 8; color: "#252530"; border.color: cardBorder; border.width: 1
                                Text { anchors.centerIn: parent; text: "Fill all"; color: textMain; font.pixelSize: 11 }
                                MouseArea { anchors.fill: parent; onClicked: fillAllZones() } }
                            Rectangle { width: 90; height: 30; radius: 8; color: kbZoneView ? accent : "#252530"; border.color: cardBorder; border.width: 1
                                Text { anchors.centerIn: parent; text: kbZoneView ? "Zones 126" : "Keys"; color: kbZoneView ? "white" : textMain; font.pixelSize: 11 }
                                MouseArea { anchors.fill: parent; onClicked: kbZoneView = !kbZoneView } }
                            Text { text: "Left click paints, right click erases"; color: textSub; font.pixelSize: 11 }
                        }

                    }
                }

            }


        }
}
}
