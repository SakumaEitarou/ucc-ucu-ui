import QtQuick 2.15
import QtQuick.Layouts 1.15
Item {
    id: root; anchors.fill: parent
    property color card:"#10121c"; property color cardBorder:"#262a3d"
    property color textMain:"#ffffff"; property color textSub:"#a7b0c2"; property color accent:"#4be3a2"
    property var profiles:[]; property string activeId:""; property int sel:0; property string status:""
    property bool dirty:false; property bool menuOpen:false
    function reload(){
        try{
            activeId=JSON.parse(Telemetry.activeProfileJson()).id||""
            var list=[],defs=JSON.parse(Telemetry.defaultProfilesJson()),cust=JSON.parse(Telemetry.customProfilesJson())
            for(var i=0;i<defs.length;i++){defs[i].builtIn=true;list.push(defs[i])}
            for(var j=0;j<cust.length;j++){cust[j].builtIn=false;list.push(cust[j])}
            profiles=list
            for(var k=0;k<list.length;k++) if(list[k].id===activeId) sel=k
            dirty=false; status=""
        }catch(e){status="uccd: "+e}
    }
    Component.onCompleted: reload()
    function cur(){return profiles.length>sel?profiles[sel]:null}
    function cleanName(p){return p?p.name.replace(" [Built-in]",""):""}
    function touch(){profiles=profiles.slice();dirty=true;applyTimer.restart()}
    function saveApply(){
        var p=cur(); if(!p||p.builtIn) return
        var c=JSON.parse(JSON.stringify(p)); delete c.builtIn
        var j=JSON.stringify(c)
        status=(Telemetry.saveCustomProfileJson(j)&&Telemetry.applyProfileJson(j))?"Saved + applied":"Save/Apply failed"
        dirty=false
    }
    Timer{id:applyTimer;interval:700;onTriggered:root.saveApply()}
    function applySelected(){var p=cur();if(!p)return;status=Telemetry.setActiveProfile(p.id)?"Applied: "+cleanName(p):"SetActiveProfile failed";reload()}
    function copyProfile(){
        var p=cur(); if(!p)return
        var c=JSON.parse(JSON.stringify(p)); delete c.builtIn
        c.id="xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx".replace(/[xy]/g,function(ch){var r=Math.random()*16|0;return (ch==="x"?r:(r&0x3|0x8)).toString(16)})
        c.name=cleanName(p)+" Copy"
        status=Telemetry.saveCustomProfileJson(JSON.stringify(c))?"Copied: "+c.name:"Copy failed"; reload()
    }
    function deleteProfile(){var p=cur();if(!p||p.builtIn)return;status=Telemetry.deleteCustomProfile(p.id)?"Deleted: "+cleanName(p):"Delete failed";reload()}

    component SliderRow: ColumnLayout{
        property color col:accent
        property string title:""; property string sub:""; property real value:0
        property real minV:0; property real maxV:100; property real step:1; property string unit:""
        property bool editable:true; signal moved(real v)
        Layout.fillWidth:true; spacing:5
        RowLayout{Layout.fillWidth:true
            ColumnLayout{spacing:1
                Text{text:title;color:textMain;font.pixelSize:15}
                Text{visible:sub!=="";text:sub;color:textSub;font.pixelSize:11}}
            Item{Layout.fillWidth:true}
            Rectangle{width:122;height:42;radius:8;color:"#0d0f18";border.color:cardBorder
                Text{anchors.centerIn:parent;color:textMain;font.pixelSize:16
                    text:(unit==="+"?"+":"")+Math.round(value)+"  "+(unit==="+"?"W":unit)}}}
        Item{Layout.fillWidth:true;height:26
            Rectangle{anchors.verticalCenter:parent.verticalCenter;width:parent.width;height:6;radius:3;color:"#3a4358"}
            Rectangle{anchors.verticalCenter:parent.verticalCenter;height:6;radius:3;color:col
                width:parent.width*Math.max(0,Math.min(1,(value-minV)/(maxV-minV)))}
            Rectangle{width:22;height:22;radius:11;color:"white";anchors.verticalCenter:parent.verticalCenter
                x:parent.width*Math.max(0,Math.min(1,(value-minV)/(maxV-minV)))-11}
            MouseArea{anchors.fill:parent;enabled:editable
                function set(mx){var f=Math.max(0,Math.min(1,mx/width));var v=minV+f*(maxV-minV);v=Math.round(v/step)*step;moved(v)}
                onPressed:set(mouse.x); onPositionChanged:if(pressed)set(mouse.x)}}
        RowLayout{Layout.fillWidth:true
            Text{text:Math.round(minV)+" "+(unit==="+"?"W":unit);color:textSub;font.pixelSize:11}
            Item{Layout.fillWidth:true}
            Text{text:(unit==="+"?"+":"")+Math.round(maxV)+" "+(unit==="+"?"W":unit);color:textSub;font.pixelSize:11}}
    }
    component Card: Rectangle{
        property string title:""; property string icon:""; property string footer:""; property int h:300; property color accentColor:accent
        default property alias content:inner.data
        Layout.fillWidth:true; Layout.preferredHeight:h; Layout.minimumHeight:h
        Layout.preferredWidth: root.width<900 ? col.width : (col.width-16)/2
        radius:18; color:card; border.color:Qt.rgba(accentColor.r,accentColor.g,accentColor.b,0.45); border.width:1
        ColumnLayout{anchors.fill:parent;anchors.margins:20;spacing:14
            RowLayout{Layout.fillWidth:true;spacing:12
                Rectangle{width:42;height:42;radius:10;color:Qt.rgba(accentColor.r,accentColor.g,accentColor.b,0.16);border.color:Qt.rgba(accentColor.r,accentColor.g,accentColor.b,0.55)
                    Text{visible:icon!=="cpu"&&icon!=="gpu"&&icon!=="battery";anchors.centerIn:parent;text:icon;color:accentColor;font.pixelSize:20}
                    Item{visible:icon==="cpu";anchors.centerIn:parent;width:24;height:24
                        Row{x:4;y:0;spacing:4
                            Rectangle{width:2;height:5;color:accentColor}Rectangle{width:2;height:5;color:accentColor}
                            Rectangle{width:2;height:5;color:accentColor}Rectangle{width:2;height:5;color:accentColor}}
                        Row{x:4;y:19;spacing:4
                            Rectangle{width:2;height:5;color:accentColor}Rectangle{width:2;height:5;color:accentColor}
                            Rectangle{width:2;height:5;color:accentColor}Rectangle{width:2;height:5;color:accentColor}}
                        Column{x:0;y:4;spacing:4
                            Rectangle{width:5;height:2;color:accentColor}Rectangle{width:5;height:2;color:accentColor}
                            Rectangle{width:5;height:2;color:accentColor}Rectangle{width:5;height:2;color:accentColor}}
                        Column{x:19;y:4;spacing:4
                            Rectangle{width:5;height:2;color:accentColor}Rectangle{width:5;height:2;color:accentColor}
                            Rectangle{width:5;height:2;color:accentColor}Rectangle{width:5;height:2;color:accentColor}}
                        Rectangle{x:5;y:5;width:14;height:14;radius:2;color:"transparent";border.color:accentColorColor;border.width:2
                            Rectangle{anchors.centerIn:parent;width:6;height:6;radius:1;color:accentColor}}}
                    Item{visible:icon==="gpu";anchors.centerIn:parent;width:26;height:20
                        Rectangle{width:26;height:15;radius:2;color:"transparent";border.color:accentColorColor;border.width:2
                            Rectangle{x:4;y:3;width:9;height:9;radius:5;color:"transparent";border.color:accentColorColor;border.width:2
                                Rectangle{anchors.centerIn:parent;width:3;height:3;radius:2;color:accentColor}}
                            Column{x:17;y:3;spacing:2
                                Rectangle{width:6;height:2;color:accentColor}
                                Rectangle{width:6;height:2;color:accentColor}
                                Rectangle{width:6;height:2;color:accentColor}}}
                        Rectangle{x:3;y:15;width:12;height:3;color:accentColor}
                        Rectangle{x:17;y:15;width:4;height:3;color:accentColor}}
                    Item{visible:icon==="battery";anchors.centerIn:parent;width:26;height:16
                        Rectangle{width:22;height:14;radius:3;color:"transparent";border.color:accentColorColor;border.width:2
                            Rectangle{x:2;y:2;width:14;height:10;radius:1;color:accentColor}}
                        Rectangle{x:23;y:4;width:3;height:6;radius:1;color:accentColor}}
                }
                Rectangle{width:ttl.implicitWidth+36;height:36;radius:18;color:Qt.rgba(accentColor.r,accentColor.g,accentColor.b,0.14);border.color:Qt.rgba(accentColor.r,accentColor.g,accentColor.b,0.55)
                    Text{id:ttl;anchors.centerIn:parent;text:title;color:accentColor;font.pixelSize:17;font.bold:true}}
                Item{Layout.fillWidth:true}
                Text{text:"ⓘ";color:textSub;font.pixelSize:18}}
            ColumnLayout{id:inner;Layout.fillWidth:true;spacing:14}
            Item{Layout.fillHeight:true}
            Rectangle{visible:footer!=="";Layout.fillWidth:true;height:1;color:cardBorder}
            Text{visible:footer!=="";text:footer;color:textSub;font.pixelSize:12}}
    }
    component Btn: Rectangle{
        property string label:""; property bool primary:false; property bool danger:false; signal clicked()
        Layout.preferredWidth:Math.max(52,txt.implicitWidth+44);Layout.minimumWidth:Layout.preferredWidth
        Layout.preferredHeight:44;height:44;radius:10
        color:primary?"#1e3a30":(danger?"#3a1d24":"#232936")
        border.color:primary?accent:(danger?"#8a3a4a":cardBorder);border.width:1
        Text{id:txt;anchors.centerIn:parent;text:label;color:danger?"#ff8a9a":"white";font.pixelSize:14}
        MouseArea{anchors.fill:parent;onClicked:parent.clicked()}
    }
    component Drop: ColumnLayout{
        property string label:""; property string value:""; signal clicked()
        Layout.fillWidth:true; spacing:6
        Text{text:label;color:textSub;font.pixelSize:13}
        Rectangle{Layout.fillWidth:true;height:46;radius:8;color:"#0d0f18";border.color:cardBorder
            RowLayout{anchors.fill:parent;anchors.leftMargin:14;anchors.rightMargin:12
                Text{text:value;color:textMain;font.pixelSize:15}Item{Layout.fillWidth:true}
                Text{text:"⌄";color:textSub;font.pixelSize:16}}
            MouseArea{anchors.fill:parent;onClicked:parent.parent.clicked()}}
    }

    Flickable{anchors.fill:parent;anchors.margins:22;contentHeight:col.implicitHeight+10;clip:true
    ColumnLayout{id:col;width:parent.width;spacing:16
        RowLayout{Layout.fillWidth:true;spacing:10
            ColumnLayout{spacing:3
                Text{text:"Profiles";color:textMain;font.pixelSize:28}
                Text{text:"Tune CPU, power limits, GPU and battery behavior.";color:textSub;font.pixelSize:13}}
            Item{Layout.fillWidth:true}
            Btn{label:"Undo";onClicked:root.reload()}
            Btn{label:"Copy";onClicked:root.copyProfile()}
            Btn{label:"Delete";danger:true;onClicked:root.deleteProfile()}
        }
        Rectangle{Layout.fillWidth:true;Layout.preferredHeight:56;radius:14;color:"#0d0f18";border.color:cardBorder
            RowLayout{anchors.fill:parent;anchors.margins:6;spacing:6
                Repeater{model:root.profiles
                    Rectangle{Layout.fillWidth:true;Layout.fillHeight:true;radius:10
                        color:index===root.sel?"#3a2d6e":(hov.containsMouse?"#232936":"transparent")
                        border.color:index===root.sel?"#8b6cff":"transparent";border.width:1
                        Behavior on color{ColorAnimation{duration:140}}
                        ColumnLayout{anchors.centerIn:parent;spacing:1
                            Text{text:root.cleanName(modelData);color:index===root.sel?"white":textSub
                                font.pixelSize:14;font.bold:index===root.sel;Layout.alignment:Qt.AlignHCenter}
                            Text{text:modelData.id===root.activeId?"active":(modelData.builtIn?"built-in":"custom")
                                color:index===root.sel?"#b79cff":textSub;font.pixelSize:10;Layout.alignment:Qt.AlignHCenter}}
                        MouseArea{id:hov;anchors.fill:parent;hoverEnabled:true
                            onClicked:{if(root.sel!==index){root.sel=index;root.applySelected()}}}}
                }
            }
        }
        Text{visible:root.status!=="";text:root.status;color:accent;font.pixelSize:12}
        GridLayout{Layout.fillWidth:true;columns:root.width<900?1:2;columnSpacing:16;rowSpacing:16
            Card{title:"CPU";accentColor:"#b06ee8";icon:"cpu";h:470
                footer:"▣  Ryzen 9 9955HX3D • "+(root.cur()?root.cur().cpu.onlineCores:32)+" threads"
                SliderRow{col:"#b06ee8";title:"Min frequency";unit:"MHz";minV:1480;maxV:5460;step:10
                    value:root.cur()?root.cur().cpu.scalingMinFrequency/1000:1480
                    editable:root.cur()&&!root.cur().builtIn
                    onMoved:{root.cur().cpu.scalingMinFrequency=v*1000;root.touch()}}
                SliderRow{col:"#b06ee8";title:"Max frequency";unit:"MHz";minV:1480;maxV:5460;step:10
                    value:root.cur()?root.cur().cpu.scalingMaxFrequency/1000:5460
                    editable:root.cur()&&!root.cur().builtIn
                    onMoved:{root.cur().cpu.scalingMaxFrequency=v*1000;root.touch()}}
                RowLayout{Layout.fillWidth:true;spacing:14
                    Drop{label:"Governor";value:root.cur()&&root.cur().cpu.governor?root.cur().cpu.governor:"default"
                        onClicked:{if(!root.cur()||root.cur().builtIn)return;var vals=["performance","powersave","schedutil","ondemand"];root.cur().cpu.governor=vals[(vals.indexOf(root.cur().cpu.governor)+1)%vals.length];root.touch()}}
                    Drop{label:"Energy preference";value:root.cur()&&root.cur().cpu.energyPerformancePreference?root.cur().cpu.energyPerformancePreference:"default"
                        onClicked:{if(!root.cur()||root.cur().builtIn)return;var vals=["performance","balance_performance","balance_power","power"];root.cur().cpu.energyPerformancePreference=vals[(vals.indexOf(root.cur().cpu.energyPerformancePreference)+1)%vals.length];root.touch()}}
                }
            }
            Card{title:"Power Limits";accentColor:"#e8b84b";icon:"⚡";h:470
                footer:"▥  PL1 / PL2 / PL4 from profile"+(root.cur()&&root.cur().odmProfile.name?" • ODM: "+root.cur().odmProfile.name:"")
                SliderRow{col:"#e8b84b";title:"Sustained";sub:"Long-term PL1";unit:"W";minV:20;maxV:162;step:1
                    value:root.cur()?root.cur().odmPowerLimits.tdpValues[0]:0
                    editable:root.cur()&&!root.cur().builtIn
                    onMoved:{root.cur().odmPowerLimits.tdpValues[0]=v;root.touch()}}
                SliderRow{col:"#e8b84b";title:"Boost";sub:"Short-term PL2";unit:"W";minV:20;maxV:162;step:1
                    value:root.cur()?root.cur().odmPowerLimits.tdpValues[1]:0
                    editable:root.cur()&&!root.cur().builtIn
                    onMoved:{root.cur().odmPowerLimits.tdpValues[1]=v;root.touch()}}
                SliderRow{col:"#e8b84b";title:"Peak";sub:"Tau 56 ms • PL4";unit:"W";minV:20;maxV:195;step:1
                    value:root.cur()?root.cur().odmPowerLimits.tdpValues[2]:0
                    editable:root.cur()&&!root.cur().builtIn
                    onMoved:{root.cur().odmPowerLimits.tdpValues[2]=v;root.touch()}}
            }
            Card{title:"GPU";accentColor:"#22c8e5";icon:"gpu";h:300
                footer:"●  RTX 5090 Laptop • fan: "+(root.cur()&&root.cur().fan?root.cur().fan.fanProfile:"—")
                SliderRow{col:"#22c8e5";title:"GPU TDP";sub:"Base 150 W + Dynamic Boost +"+Math.max(0,Math.min(25,(root.cur()&&root.cur().nvidiaCTGPOffset!==undefined?root.cur().nvidiaCTGPOffset:80)-55))+" W";unit:"W";minV:150;maxV:175;step:5
                    value:150+Math.max(0,Math.min(25,(root.cur()&&root.cur().nvidiaCTGPOffset!==undefined?root.cur().nvidiaCTGPOffset:80)-55))
                    editable:root.cur()&&!root.cur().builtIn&&root.cur().nvidiaCTGPOffset!==undefined
                    onMoved:{root.cur().nvidiaCTGPOffset=55+(v-150);root.touch()}}
            }
            Card{title:"Battery";accentColor:"#2ee59d";icon:"battery";h:300
                Text{text:"Charging profile";color:textMain;font.pixelSize:15}
                Text{text:"Limit charge to extend lifespan";color:textSub;font.pixelSize:12}
                Rectangle{Layout.fillWidth:true;height:58;radius:12;color:"#0d0f18";border.color:cardBorder
                    RowLayout{anchors.fill:parent;anchors.margins:5;spacing:5
                        Repeater{model:[{v:"high_capacity",l:"High Capacity"},{v:"balanced",l:"Balanced"},{v:"stationary",l:"Stationary"}]
                            Rectangle{id:seg;Layout.fillWidth:true;Layout.fillHeight:true;radius:9
                                property bool active:root.cur()&&root.cur().chargingProfile===modelData.v
                                color:active?"#1e3a30":(bh.containsMouse?"#232936":"transparent")
                                border.color:active?accent:"transparent";border.width:1
                                Behavior on color{ColorAnimation{duration:140}}
                                RowLayout{anchors.centerIn:parent;spacing:8
                                    Item{width:22;height:18
                                        Rectangle{visible:modelData.v==="high_capacity";anchors.verticalCenter:parent.verticalCenter
                                            width:19;height:12;radius:3;color:"transparent";border.width:2
                                            border.color:seg.active?accent:textSub
                                            Rectangle{x:2;y:2;width:12;height:8;radius:1;color:seg.active?accent:textSub}}
                                        Rectangle{visible:modelData.v==="high_capacity";x:20;anchors.verticalCenter:parent.verticalCenter
                                            width:2;height:6;color:seg.active?accent:textSub}
                                        Rectangle{visible:modelData.v==="balanced";anchors.centerIn:parent;width:15;height:15
                                            radius:8;color:"transparent";border.width:2;rotation:-35
                                            border.color:seg.active?accent:textSub}
                                        Column{visible:modelData.v==="stationary";anchors.centerIn:parent;spacing:0
                                            Row{spacing:5;anchors.horizontalCenter:parent.horizontalCenter
                                                Rectangle{width:3;height:6;color:accent}
                                                Rectangle{width:3;height:6;color:accent}}
                                            Rectangle{width:13;height:8;radius:3;color:accent;anchors.horizontalCenter:parent.horizontalCenter}
                                            Rectangle{width:3;height:5;color:accent;anchors.horizontalCenter:parent.horizontalCenter}}
                                    }
                                    Text{text:modelData.l;color:seg.active?"white":textSub
                                        font.pixelSize:14;font.bold:seg.active}}
                                MouseArea{id:bh;anchors.fill:parent;hoverEnabled:true
                                    onClicked:{
                                        if(!root.cur())return
                                        if(root.cur().builtIn){root.status="Built-in profile is read-only — copy it to change charging";return}
                                        root.cur().chargingProfile=modelData.v
                                        root.profiles=root.profiles.slice()
                                        root.saveApply()
                                        root.status="Charging: "+modelData.l+" — "+root.status
                                    }}}
                        }
                    }
                }
                Text{color:textSub;font.pixelSize:12
                    text:root.cur()&&root.cur().chargingProfile==="stationary"?"Charges to 80% and keeps the battery at that level."
                        :root.cur()&&root.cur().chargingProfile==="balanced"?"Charges to 90% — a middle ground."
                        :"Charges to 100% for maximum runtime."}
                Rectangle{Layout.fillWidth:true;height:1;color:cardBorder}
                RowLayout{Layout.fillWidth:true
                    Text{text:"▭  Current charge";color:textSub;font.pixelSize:13}Item{Layout.fillWidth:true}
                    Text{text:Telemetry.batPct+"% • "+Telemetry.batStatus;color:textMain;font.pixelSize:13}}
            }
        }
        RowLayout{Layout.fillWidth:true
            Btn{visible:root.cur()&&root.cur().id!==root.activeId;label:"Apply profile";primary:true;onClicked:root.applySelected()}
            Item{Layout.fillWidth:true}
            Rectangle{height:36;width:dot.implicitWidth+32;radius:10;color:"#1a1d2e";border.color:cardBorder
                Text{id:dot;anchors.centerIn:parent;color:textSub;font.pixelSize:12
                    text:root.cur()&&root.cur().builtIn?"Built-in profile is read-only — copy it to edit":(root.dirty?"● Saving…":"● Changes apply immediately")}}
        }
    }}
}
