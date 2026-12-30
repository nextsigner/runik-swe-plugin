#ifndef SWEQML_H
#define SWEQML_H

#include <QJsonObject>
#include <QObject>
#include <QString>
#include <QStringList>
#include <QVector>

// Swiss Ephemeris en QML (import runik.Swe; Swe { }). Es el SwissEphManager que venía
// dentro de la APK de Runik, con las mismas funciones. La clase se llama distinto a
// propósito: en una APK que todavía trae la otra, Qt confundiría los dos tipos.
class SweQml : public QObject
{
    Q_OBJECT
public:
    explicit SweQml(QObject *parent = nullptr);
    ~SweQml();

    // Carpeta de las efemérides (.se1). No hace falta llamarla: se usan solas las del plugin.
    // Con "auto", vacío o una carpeta sin efemérides, también las del plugin.
    Q_INVOKABLE void setSwePath(const QString &swePath);
    // La carpeta en uso, o vacío si no se encontró ninguna
    Q_INVOKABLE QString getSwePath();
    // Versión de la biblioteca Swiss Ephemeris
    Q_INVOKABLE QString versionSwe() const;

    // Atención: acá va primero la longitud, y en getHousesPos la latitud
    Q_INVOKABLE QString getBodiePosJson(int bi, int a, int m, int d, int h, int min, double gmt,
                                        double lon, double lat, double alt);
    Q_INVOKABLE QString getHousesPos(int a, int m, int d, int h, int min, double gmt,
                                     double lat, double lon, int alt, const QString &hsys = QString());
    Q_INVOKABLE QVector<int> getSolarReturn(double targetSunLong, int targetYear, int birthMonth,
                                            int birthDay, double gmt);
    Q_INVOKABLE QString getLunarEvents(int year, double gmt);
    Q_INVOKABLE double findMoonPhase(double startJd, double targetPhase);
    Q_INVOKABLE QJsonObject searchAspsBodieFromLong(int di, int mi, int ai, int planeta_num_ignorado,
                                                    double longitud_objetivo, int df, int mf, int af,
                                                    double tol, QStringList aaBodiesIndexs);
    Q_INVOKABLE QJsonObject jdToDateTimeJson(double jdUT, double gmt);

private:
    void preparar();
    QString carpetaDelPlugin();
};

#endif // SWEQML_H
