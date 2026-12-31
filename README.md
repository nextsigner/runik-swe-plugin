# runik-swe-plugin

Plugin para [Runik](https://github.com/nextsigner/runik) con
[Swiss Ephemeris](https://www.astro.com/swisseph/), la biblioteca de cálculos astronómicos y astrológicos
de Astrodienst: posiciones de los cuerpos, casas, retornos solares, lunas, eclipses y aspectos. Runik lo
descarga y lo carga en tiempo de ejecución.

Antes venía dentro de la APK de Runik (`import swe 1.0`). Desde la **v1.12.30.0** la APK ya no lo trae:
**toda app que necesite estos cálculos carga este plugin**. Tiene las mismas funciones y da los mismos
resultados. Lo usan [zoolv6](https://github.com/nextsigner/zoolv6) y
[zoolar](https://github.com/nextsigner/zoolar).

## Probarlo

1. Instalar Runik desde [Releases](https://github.com/nextsigner/runik/releases/latest).
2. Abrir `https://github.com/nextsigner/runik-swe-plugin` en Runik con **Actualizar**.

Muestra la posición de cada cuerpo en este momento y las próximas lunas. Así también se **actualiza** el
plugin en el teléfono. Si ya se había usado la versión anterior, cerrar Runik y volver a abrirlo.

## Compilar

Con el **mismo Qt que Runik** (6.11.1) y los kits de Android:

```sh
git pull
sh compilar.sh        # 64 y 32 bits (o: sh compilar.sh 64)
git add lib
git commit -m "Plugin compilado"
git push
```

Si no encuentra Qt o el NDK:

```sh
QT=/ruta/a/Qt/6.11.1 ANDROID_NDK_ROOT=/ruta/al/ndk sh compilar.sh
```

Los `.so` compilados tienen que quedar subidos en `lib/`, porque de ahí los descarga Runik.

## Usarlo en una app

Lo más simple es copiar [`CargadorSwe.qml`](CargadorSwe.qml) a la app. Carga el plugin, lo descarga si
falta y avisa cuando está listo:

```qml
import QtQuick

Window {
    visible: true
    CargadorSwe {
        id: cargador
        onListo: {
            // El Sol (0) el 20/6/1975 a las 23:04, GMT -3, en Malargüe
            let sol = JSON.parse(swe.getBodiePosJson(0, 1975, 6, 20, 23, 4, -3, -69.61, -35.47, 1400))
            console.log(sol.gdec, sol.is, sol.rsgdeg, sol.mdeg)
        }
        onFallo: function (error) { console.log(error) }
    }
    Component.onCompleted: cargador.cargar()
}
```

En una APK anterior a la v1.12.30.0, si el plugin no se puede usar, `CargadorSwe` usa la copia de la APK
(`deLaApk` queda en verdadero).

Sin `CargadorSwe`: `plugins.cargar("runik-swe-plugin")` y después
`Qt.createQmlObject("import runik.Swe; Swe { }", app)`. El `import` no puede ir arriba de `main.qml`,
porque se lee antes de cargar el plugin.

## Funciones

Todas las fechas son del calendario gregoriano. `gmt` son las horas de diferencia y acepta fracciones (5.5).

| Función | Devuelve |
|---|---|
| `getBodiePosJson(cuerpo, a, m, d, h, min, gmt, lon, lat, alt)` | Texto JSON: `gdec` (longitud, 0 a 360), `is` (signo, 0 a 11), `rsgdeg`, `mdeg`, `sdeg` (grado, minuto y segundo dentro del signo) e `isRetro`. Es la posición topocéntrica. `{}` si falla. |
| `getHousesPos(a, m, d, h, min, gmt, lat, lon, alt, sistema)` | Texto JSON: `ph` (`h1` a `h12`), `asc`, `mc`, `vertex`. `sistema` es la letra de Swiss Ephemeris: `P` Placidus, `T` topocéntrico, `K` Koch... `{}` si no existe en esa latitud. |
| `getSolarReturn(gdecSol, año, mes, dia, gmt)` | `[a, m, d, h, min]` del retorno solar. `mes` y `dia` son los del nacimiento. |
| `getLunarEvents(año, gmt)` | Texto JSON: `lunas_nuevas`, `lunas_llenas`, `eclipses_lunares`, `eclipses_solares`. |
| `findMoonPhase(jd, fase)` | Día juliano de la fase más cercana: 0 nueva, 90, 180 llena, 270. |
| `searchAspsBodieFromLong(di, mi, ai, 0, longitud, df, mf, af, tolerancia, cuerpos)` | Objeto con el primer aspecto a esa longitud entre dos fechas; `isData` dice si hubo. |
| `jdToDateTimeJson(jd, gmt)` | Objeto con `a`, `m`, `d`, `h`, `min`. |
| `setSwePath(carpeta)` | Usa otras efemérides. No hace falta: con `"auto"`, o si en esa carpeta no hay, usa las del plugin. |
| `getSwePath()`, `versionSwe()` | La carpeta en uso y la versión de Swiss Ephemeris. |

**Atención:** en `getBodiePosJson` va primero la longitud, y en `getHousesPos` primero la latitud.

Cuerpos: 0 Sol, 1 Luna, 2 Mercurio, 3 Venus, 4 Marte, 5 Júpiter, 6 Saturno, 7 Urano, 8 Neptuno, 9 Plutón,
11 Nodo Norte, 12 Lilith, 15 Quirón, 16 Pholus, 17 Ceres, 18 Pallas, 19 Juno, 20 Vesta, 56 Selena (Luna Blanca).

## Efemérides

La carpeta `ephe` cubre los años 1200 a 2399, igual que la APK. Para otras fechas se agregan ahí los
`.se1` que [publica Astrodienst](https://github.com/aloistr/swisseph/tree/master/ephe).

## Runik Linux

También está compilado para Runik Linux (Alpine 3.24, `linux-x86_64`). Funciona igual que en Android.

Se compila dentro de Alpine 3.24 con `sh compilar_linux.sh`. No sirve para Ubuntu ni otras distribuciones con glibc.

## Licencia

Swiss Ephemeris es Copyright (C) 1997-2021 Astrodienst AG, y se usa bajo la licencia
[GNU AGPL versión 3](https://www.gnu.org/licenses/agpl-3.0.html). Este plugin se publica con la misma
licencia. El código fuente completo está en este repositorio.
