#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTimer>
#include <QDir>
#include <QDebug>
#include <QDBusInterface>
#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusVariant>
#include <QJsonDocument>
#include <QJsonArray>
#include <QtMath>
#include <QJsonObject>
#include <QQuickWindow>
#include <QFile>
#include <QRegularExpression>

static int readSysfsInt(const QString &path, int fallback = -1) {
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly | QIODevice::Text)) return fallback;
    bool ok = false;
    int v = QString::fromUtf8(f.readAll()).trimmed().toInt(&ok);
    return ok ? v : fallback;
}
static QString readSysfsStr(const QString &path) {
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly | QIODevice::Text)) return QString();
    return QString::fromUtf8(f.readAll()).trimmed();
}

class RealTelemetry : public QObject {
    Q_OBJECT
    Q_PROPERTY(int cpuTemp READ cpuTemp NOTIFY updated)
    Q_PROPERTY(int cpuLoad READ cpuLoad NOTIFY updated)
    Q_PROPERTY(int gpuTemp READ gpuTemp NOTIFY updated)
    Q_PROPERTY(int cpuFan READ cpuFan NOTIFY updated)
    Q_PROPERTY(int cpuFanPct READ cpuFanPct NOTIFY updated)
    Q_PROPERTY(int gpuFanPct READ gpuFanPct NOTIFY updated)
    Q_PROPERTY(int cpuFreq READ cpuFreq NOTIFY updated)
    Q_PROPERTY(double cpuPower READ cpuPower NOTIFY updated)
    Q_PROPERTY(int gpuCoreFreq READ gpuCoreFreq NOTIFY updated)
    Q_PROPERTY(double gpuPower READ gpuPower NOTIFY updated)
    Q_PROPERTY(int gpuLoad READ gpuLoad NOTIFY updated)
    Q_PROPERTY(int vramLoad READ vramLoad NOTIFY updated)
    Q_PROPERTY(int pState READ pState NOTIFY updated)
    Q_PROPERTY(int grOffset READ grOffset NOTIFY updated)
    Q_PROPERTY(int memOffset READ memOffset NOTIFY updated)
    Q_PROPERTY(int waterFan READ waterFan NOTIFY updated)
    Q_PROPERTY(int waterPump READ waterPump NOTIFY updated)
    Q_PROPERTY(bool oasisConnected READ oasisConnected NOTIFY updated)
    Q_PROPERTY(QString waterPumpLevel READ waterPumpLevel NOTIFY updated)
    Q_PROPERTY(int memUsage READ memUsage NOTIFY updated)
    Q_PROPERTY(double memUsedGB READ memUsedGB NOTIFY updated)
    Q_PROPERTY(double memTotalGB READ memTotalGB NOTIFY updated)
    Q_PROPERTY(int batPct READ batPct NOTIFY updated)
    Q_PROPERTY(QString batStatus READ batStatus NOTIFY updated)
    Q_PROPERTY(bool batCharging READ batCharging NOTIFY updated)
    Q_PROPERTY(int batLimit READ batLimit CONSTANT)
    Q_PROPERTY(int displayBrightness READ displayBrightness NOTIFY updated)
    Q_PROPERTY(bool webcam READ webcam NOTIFY updated)
    Q_PROPERTY(bool fnLock READ fnLock NOTIFY updated)
    Q_PROPERTY(bool lbAvailable READ lbAvailable NOTIFY updated)
    Q_PROPERTY(int lbBrightness READ lbBrightness NOTIFY updated)
    Q_PROPERTY(int lbRed READ lbRed NOTIFY updated)
    Q_PROPERTY(int lbGreen READ lbGreen NOTIFY updated)
    Q_PROPERTY(int lbBlue READ lbBlue NOTIFY updated)
public:
    explicit RealTelemetry(QObject* parent=nullptr) : QObject(parent),
        iface("com.uniwill.uccd","/com/uniwill/uccd","com.uniwill.uccd", QDBusConnection::systemBus()) {}
    int cpuTemp() const { return m_cpu; }
    int cpuLoad() const { return m_cpuLoad; }
    int gpuTemp() const { return m_gpu; }
    int cpuFan() const { return m_cpuFan; }
    int cpuFanPct() const { return m_cpuFanPct; }
    int gpuFanPct() const { return m_gpuFanPct; }
    int cpuFreq() const { return m_cpuFreq; }
    double cpuPower() const { return m_cpuPower; }
    int gpuCoreFreq() const { return m_gpuCoreFreq; }
    double gpuPower() const { return m_gpuPower; }
    int gpuLoad() const { return m_gpuLoad; }
    int vramLoad() const { return m_vramLoad; }
    int pState() const { return m_pState; }
    int grOffset() const { return m_grOffset; }
    int memOffset() const { return m_memOffset; }
    int waterFan() const { return m_waterFan; }
    int waterPump() const { return m_waterPump; }
    bool oasisConnected() const { return m_connected; }
    QString waterPumpLevel() const {
        if(m_waterPump==0) return "Med";
        if(m_waterPump==1) return "Low";
        if(m_waterPump==2) return "Med";
        if(m_waterPump==3) return "High";
        return QString("%1%").arg(m_waterPump);
    }
    int memUsage() const { return m_mem; }
    double memUsedGB() const { return m_memUsedGB; }
    double memTotalGB() const { return m_memTotalGB; }
    int batPct() const { return m_bat; }
    QString batStatus() const { return m_batStatus; }
    bool batCharging() const { return m_batCharging; }
    int batLimit() const { return m_batLimit; }
    int displayBrightness() const { return m_dispBright; }
    bool webcam() const { return m_webcam; }
    bool fnLock() const { return m_fnLock; }
    bool lbAvailable() const { return m_lbAvail; }
    int lbBrightness() const { return m_lbBright; }
    int lbRed() const { return m_lbR; }
    int lbGreen() const { return m_lbG; }
    int lbBlue() const { return m_lbB; }
    Q_INVOKABLE QString loadLightingProfiles(){
        QFile f(QDir::homePath() + "/.config/ucc-ucu/lighting.json");
        if(!f.open(QIODevice::ReadOnly | QIODevice::Text)) return "[]";
        return QString::fromUtf8(f.readAll());
    }
    Q_INVOKABLE bool saveLightingProfiles(const QString &json){
        QDir().mkpath(QDir::homePath() + "/.config/ucc-ucu");
        QFile f(QDir::homePath() + "/.config/ucc-ucu/lighting.json");
        if(!f.open(QIODevice::WriteOnly | QIODevice::Text)) return false;
        f.write(json.toUtf8());
        return true;
    }
    Q_INVOKABLE QString loadLightingState(){
        QFile f(QDir::homePath() + "/.config/ucc-ucu/lighting-state.json");
        if(!f.open(QIODevice::ReadOnly | QIODevice::Text)) return "{}";
        return QString::fromUtf8(f.readAll());
    }
    Q_INVOKABLE bool saveLightingState(const QString &json){
        QDir().mkpath(QDir::homePath() + "/.config/ucc-ucu");
        QFile f(QDir::homePath() + "/.config/ucc-ucu/lighting-state.json");
        if(!f.open(QIODevice::WriteOnly | QIODevice::Text)) return false;
        f.write(json.toUtf8());
        return true;
    }
    Q_INVOKABLE bool setLightBar(int brightness, int r, int g, int b){
        m_lbBright=qBound(0,brightness,100); m_lbR=qBound(0,r,255); m_lbG=qBound(0,g,255); m_lbB=qBound(0,b,255);
        QString json = QString("{\"brightness\":%1,\"red\":%2,\"green\":%3,\"blue\":%4}")
            .arg(m_lbBright).arg(qRound(255.0*qPow(m_lbR/255.0,2.0)*0.55)).arg(qRound(255.0*qPow(m_lbG/255.0,2.0))).arg(qRound(255.0*qPow(m_lbB/255.0,2.0)*0.92));
        auto res = iface.call("SetLightBarStateJSON", json);
        Q_EMIT updated();
        return res.type() != QDBusMessage::ErrorMessage;
    }
    Q_INVOKABLE void setLightBarEffect(const QString &json){
        iface.asyncCall("SetLightBarStateJSON", json);
    }
    Q_INVOKABLE QString keyboardStatesJson() {
        auto r = iface.call("GetKeyboardBacklightStatesJSON");
        if(r.arguments().isEmpty()) return QString("[]");
        auto arr = QJsonDocument::fromJson(r.arguments().first().toString().toUtf8()).array();
        QJsonArray out;
        for(auto v : arr){
            auto o = v.toObject();
            o["red"] = qMin(255, qRound(o.value("red").toInt()/0.28));
            o["blue"] = qMin(255, qRound(o.value("blue").toInt()/0.72));
            out.append(o);
        }
        return QString::fromUtf8(QJsonDocument(out).toJson(QJsonDocument::Compact));
    }
    Q_INVOKABLE void setKeyboardEffect(const QString &json){
        iface.asyncCall("SetKeyboardEffectJSON", json);
    }
    Q_INVOKABLE bool setKeyboardAll(int brightness, double r, double g, double b){
        int zones = 126;
        auto rc = iface.call("GetKeyboardBacklightCapabilitiesJSON");
        if(!rc.arguments().isEmpty()){
            auto obj = QJsonDocument::fromJson(rc.arguments().first().toString().toUtf8()).object();
            if(obj.contains("zones")) zones = obj["zones"].toInt();
        }
        QStringList items;
        QString one = QString("{\"brightness\":%1,\"red\":%2,\"green\":%3,\"blue\":%4}")
            .arg(qBound(0,brightness,50)).arg(qRound(qBound(0.0,r,255.0)*0.25)).arg(qRound(qBound(0.0,g,255.0)*0.92)).arg(qRound(qBound(0.0,b,255.0)*0.65));
        for(int i=0;i<zones;i++) items << one;
        iface.call("SetKeyboardBacklightStatesJSON", "[" + items.join(",") + "]");
        return true;
    }
    Q_INVOKABLE bool setKeyboardZones(const QString &colorsJson, int brightness){
        auto arr = QJsonDocument::fromJson(colorsJson.toUtf8()).array();
        QStringList items;
        static int frame = 0;
        ++frame;
        int idx = 0;
        for(auto v : arr){
            auto c = v.toArray();
            double dith = ((frame + idx) % 2) ? 0.5 : -0.5;
            ++idx;
            items << QString("{\"brightness\":%1,\"red\":%2,\"green\":%3,\"blue\":%4}")
                .arg(qBound(0,brightness,50))
                .arg(qBound(0, qRound(qBound(0.0,c[0].toDouble(),255.0)*0.25 + dith), 255))
                .arg(qBound(0, qRound(qBound(0.0,c[1].toDouble(),255.0)*0.92 + dith), 255))
                .arg(qBound(0, qRound(qBound(0.0,c[2].toDouble(),255.0)*0.65 + dith), 255));
        }
        auto res = iface.call("SetKeyboardBacklightStatesJSON", "[" + items.join(",") + "]");
        return res.type() != QDBusMessage::ErrorMessage;
    }
    Q_INVOKABLE void setDisplayBrightness(int v){ if(v<0)v=0; if(v>100)v=100; m_dispBright=v; iface.call("SetDisplayBrightness", v); Q_EMIT updated(); }
    Q_INVOKABLE void setWebcam(bool on){ m_webcam=on; iface.call("SetWebcam", on); Q_EMIT updated(); }
    Q_INVOKABLE void setFnLock(bool on){ m_fnLock=on; iface.call("SetFnLockStatus", on); Q_EMIT updated(); }
    Q_INVOKABLE void refresh() {
        m_connected = getBool("GetWaterCoolerConnected");
        { int b = getInt("GetDisplayBrightness"); if(b>=0 && b<=100) m_dispBright = b; }
        m_webcam = getBool("GetWebcamSWStatus");
        m_fnLock = getBool("GetFnLockStatus");
        { auto rLb = iface.call("GetLightBarStateJSON");
          if(!rLb.arguments().isEmpty()){
              auto obj = QJsonDocument::fromJson(rLb.arguments().first().toString().toUtf8()).object();
              m_lbAvail = obj.value("available").toBool();
              if(m_lbAvail){
                  m_lbBright = obj.value("brightness").toInt();
                  m_lbR = qMin(255, qRound(255.0*qSqrt(qMin(1.0, obj.value("red").toInt()/0.55/255.0))));
                  m_lbG = qMin(255, qRound(255.0*qSqrt(obj.value("green").toInt()/255.0)));
                  m_lbB = qMin(255, qRound(255.0*qSqrt(qMin(1.0, obj.value("blue").toInt()/0.92/255.0))));
              }
          } }
        m_waterFan = getInt("GetWaterCoolerFanSpeed");
        m_waterPump = getInt("GetWaterCoolerPumpLevel");
        auto rCpuPow = iface.call("GetCpuPowerValuesJSON");
        if(!rCpuPow.arguments().isEmpty()){
            auto obj = QJsonDocument::fromJson(rCpuPow.arguments().first().toString().toUtf8()).object();
            if(obj.contains("powerDraw")) m_cpuPower = obj["powerDraw"].toDouble();
        }
        m_cpuFreq = readCpuFreqMHz();
        auto rDGpu = iface.call("GetDGpuInfoValuesJSON");
        if(!rDGpu.arguments().isEmpty()){
            auto obj = QJsonDocument::fromJson(rDGpu.arguments().first().toString().toUtf8()).object();
            if(obj.contains("temp")) m_gpu = obj["temp"].toInt();
            if(obj.contains("coreFrequency")) m_gpuCoreFreq = obj["coreFrequency"].toInt();
            if(obj.contains("powerDraw")) m_gpuPower = obj["powerDraw"].toDouble();
            if(obj.contains("computeUtilPct")) m_gpuLoad = obj["computeUtilPct"].toInt();
            if(obj.contains("memoryUtilPct")) m_vramLoad = obj["memoryUtilPct"].toInt();
            if(obj.contains("currentPstate")) m_pState = obj["currentPstate"].toInt();
            if(obj.contains("grClockOffsetMHz")) m_grOffset = obj["grClockOffsetMHz"].toInt();
            if(obj.contains("memClockOffsetMHz")) m_memOffset = obj["memClockOffsetMHz"].toInt();
        }
        int cpuT=0,cpuS=0,gpuT=0,gpuS=0;
        parseSafe("GetFanDataCPU", cpuT, cpuS);
        parseSafe("GetFanDataGPU1", gpuT, gpuS);
        if(cpuT>0) m_cpu=cpuT;
        if(cpuS>0) m_cpuFanPct=cpuS;
        if(gpuS>0) m_gpuFanPct=gpuS;
        m_cpuFan = 1500 + m_cpuFanPct*15;
        m_cpuLoad = readCpuLoad();
        m_mem = readMemPct();
        // BATTERY sysfs: /sys capacity 95, status Not charging (uccd дает 87 - не используем)
    {
        QString batDir;
        for (const QString &e : QDir("/sys/class/power_supply").entryList(QDir::Dirs | QDir::NoDotAndDotDot)) {
            if (e.startsWith("BAT")) { batDir = "/sys/class/power_supply/" + e; break; }
        }
        if (!batDir.isEmpty()) {
            int cap = readSysfsInt(batDir + "/capacity", -1);
            QString status = readSysfsStr(batDir + "/status");
            if (cap >= 0 && cap <= 100) m_bat = cap;
            m_batCharging = (status == "Charging");
            if (status == "Charging") m_batStatus = "AC Connected - Charging - Standard";
            else if (status == "Not charging") m_batStatus = "AC Connected - Not charging - Standard";
            else if (status == "Full") m_batStatus = "AC Connected - Full - Standard";
            else if (status == "Discharging") m_batStatus = "Discharging - Standard";
            else m_batStatus = "AC Connected - Standard";
        }
    }
        qDebug() << "LIVE CPU" << m_cpu << m_cpuFanPct << m_cpuFreq << m_cpuPower << "GPU" << m_gpu << m_gpuCoreFreq << m_gpuPower << m_gpuLoad << m_vramLoad;
        Q_EMIT updated();
    }

    Q_INVOKABLE QString activeProfileJson() { auto r = iface.call("GetActiveProfileJSON"); return r.arguments().isEmpty() ? QString("{}") : r.arguments().first().toString(); }
    Q_INVOKABLE QString defaultProfilesJson() { auto r = iface.call("GetDefaultProfilesJSON"); return r.arguments().isEmpty() ? QString("[]") : r.arguments().first().toString(); }
    Q_INVOKABLE QString customProfilesJson() { auto r = iface.call("GetCustomProfilesJSON"); return r.arguments().isEmpty() ? QString("[]") : r.arguments().first().toString(); }
    Q_INVOKABLE bool setActiveProfile(const QString &id) { auto r = iface.call("SetActiveProfile", id); return r.type() != QDBusMessage::ErrorMessage; }
    Q_INVOKABLE bool applyProfileJson(const QString &json) { auto r = iface.call("ApplyProfile", json); return r.type() != QDBusMessage::ErrorMessage; }
    Q_INVOKABLE bool saveCustomProfileJson(const QString &json) { auto r = iface.call("SaveCustomProfile", json); return r.type() != QDBusMessage::ErrorMessage; }
    Q_INVOKABLE bool deleteCustomProfile(const QString &id) { auto r = iface.call("DeleteCustomProfile", id); return r.type() != QDBusMessage::ErrorMessage; }
signals: void updated();
private:
    int m_cpuLoad = 0;
    long long m_prevIdle = 0;
    long long m_prevTotal = 0;
    double m_memUsedGB = 8.40;
    double m_memTotalGB = 60.49;
    QString m_batStatus = "AC Connected - Not charging - Standard";
    bool m_batCharging = false;
    int m_batLimit = 80;
    int getInt(const char* n){ auto r=iface.call(n); return r.arguments().isEmpty()?0:r.arguments().first().toInt(); }
    bool getBool(const char* n){ auto r=iface.call(n); return r.arguments().isEmpty()?false:r.arguments().first().toBool(); }
    
    int readCpuLoad(){
        QFile f("/proc/stat");
        if(!f.open(QIODevice::ReadOnly)) return m_cpuLoad;
        QString line = QString::fromUtf8(f.readAll()).split("\n").first();
        auto parts = line.split(QRegularExpression("\\s+"), Qt::SkipEmptyParts);
        if(parts.size() < 5) return m_cpuLoad;
        long long idle = parts[4].toLongLong() + (parts.size()>5 ? parts[5].toLongLong() : 0);
        long long total = 0;
        for(int i=1;i<parts.size();i++) total += parts[i].toLongLong();
        if(m_prevTotal==0){ m_prevIdle=idle; m_prevTotal=total; return m_cpuLoad; }
        long long dTotal = total - m_prevTotal;
        long long dIdle = idle - m_prevIdle;
        m_prevIdle=idle; m_prevTotal=total;
        if(dTotal<=0) return m_cpuLoad;
        int load = (int)((dTotal-dIdle)*100/dTotal);
        if(load<0) load=0; if(load>100) load=100;
        m_cpuLoad = load;
        return load;
    }

    int readCpuFreqMHz(){
        QFile f("/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq");
        if(f.open(QIODevice::ReadOnly)){ int khz=f.readAll().trimmed().toInt(); if(khz>100000) return khz/1000; }
        return 5184;
    }
    int readMemPct(){
        QFile f("/proc/meminfo");
        if(f.open(QIODevice::ReadOnly)){
            QString txt=f.readAll();
            QRegularExpression reT("MemTotal:\\s+(\\d+)"), reA("MemAvailable:\\s+(\\d+)");
            auto mT=reT.match(txt); auto mA=reA.match(txt);
            if(mT.hasMatch() && mA.hasMatch()){ double totKb=mT.captured(1).toDouble(); double avKb=mA.captured(1).toDouble(); m_memTotalGB=totKb/1024.0/1024.0; m_memUsedGB=(totKb-avKb)/1024.0/1024.0; }
            if(mT.hasMatch() && mA.hasMatch()){
                int total=mT.captured(1).toInt(), avail=mA.captured(1).toInt();
                if(total>0) return 100 - (avail*100/total);
            }
        }
        return 42;
    }
    int extract(const QVariant &var){
        QVariant cur=var;
        if(cur.canConvert<QDBusVariant>()) cur=cur.value<QDBusVariant>().variant();
        if(cur.canConvert<QVariantMap>()){ auto m=cur.toMap(); if(m.contains("data")) return m["data"].toInt(); }
        if(cur.canConvert<QDBusArgument>()){ QDBusArgument arg=cur.value<QDBusArgument>(); QVariantMap map; arg>>map; if(map.contains("data")) return map["data"].toInt(); }
        return cur.toInt();
    }
    void parseSafe(const char* method, int &outTemp, int &outSpeed){
        auto reply=iface.call(method);
        if(reply.arguments().isEmpty()) return;
        QVariant v=reply.arguments().first();
        if(!v.canConvert<QDBusArgument>()) return;
        QDBusArgument outerArg=v.value<QDBusArgument>(); QVariantMap outerMap; outerArg>>outerMap;
        for(auto it=outerMap.constBegin(); it!=outerMap.constEnd(); ++it){
            QVariant inner=it.value();
            if(inner.canConvert<QDBusVariant>()) inner=inner.value<QDBusVariant>().variant();
            int data=extract(inner);
            if(it.key()=="temp") outTemp=data;
            if(it.key()=="speed") outSpeed=data;
        }
    }
    int m_cpu=67,m_gpu=47,m_cpuFan=2200,m_cpuFanPct=47,m_gpuFanPct=25,m_cpuFreq=5184,m_mem=42,m_bat=95;
    double m_cpuPower=52.4;
    int m_gpuCoreFreq=1605; double m_gpuPower=55.3; int m_gpuLoad=14,m_vramLoad=4,m_pState=0,m_grOffset=100,m_memOffset=400;
    int m_waterFan=38,m_waterPump=2; bool m_connected=true;
    bool m_lbAvail=false; int m_lbBright=0,m_lbR=255,m_lbG=255,m_lbB=255;
    int m_dispBright=50; bool m_webcam=true; bool m_fnLock=false; QDBusInterface iface;
};
int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    RealTelemetry telemetry; telemetry.refresh();
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("Telemetry", &telemetry);
    QString qmlPath = QDir::currentPath() + "/ucc-gui/qml/Main.qml";
    if(!QFile::exists(qmlPath)) qmlPath="/home/sakuma/Downloads/ucc-ucu-ui/ucc-gui/qml/Main.qml";
    engine.load(QUrl::fromLocalFile(qmlPath));
    if(engine.rootObjects().isEmpty()) return -1;
    auto *win=qobject_cast<QQuickWindow*>(engine.rootObjects().first()); if(win) win->setVisible(true);
    QTimer t; QObject::connect(&t,&QTimer::timeout,[&](){ telemetry.refresh(); }); t.start(1000);
    return app.exec();
}
#include "main.moc"

