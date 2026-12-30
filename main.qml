import QtQuick

// Prueba de runik-swe-plugin: abrir este repositorio con Runik (Actualizar).
// Muestra dónde está cada cuerpo en este momento y las próximas lunas.
Window {
    id: app
    visible: true
    width: 540
    height: 960
    visibility: Qt.platform.os === 'android' ? Window.FullScreen : Window.Windowed
    title: "Plugin Swiss Ephemeris"
    color: 'black'

    property int fs: Math.min(width, height) * 0.06
    property string estado: "Cargando…"
    property var filas: []
    readonly property var signos: ['Aries', 'Tauro', 'Géminis', 'Cáncer', 'Leo', 'Virgo', 'Libra', 'Escorpio', 'Sagitario', 'Capricornio', 'Acuario', 'Piscis']
    // Nombre y número de cada cuerpo en Swiss Ephemeris
    readonly property var cuerpos: [['Sol', 0], ['Luna', 1], ['Mercurio', 2], ['Venus', 3], ['Marte', 4], ['Júpiter', 5], ['Saturno', 6],
        ['Urano', 7], ['Neptuno', 8], ['Plutón', 9], ['Nodo Norte', 11], ['Quirón', 15], ['Lilith', 12]]

    CargadorSwe {
        id: cargador
        onListo: app.calcular()
        onFallo: function (error) { app.filas = []; app.estado = error }
        onTextoChanged: if (texto !== "") app.estado = texto
    }
    Component.onCompleted: Qt.callLater(cargador.cargar)

    function dos(n) { return (n < 10 ? '0' : '') + n }
    function calcular() {
        let swe = cargador.swe, d = new Date(), L = [], fallas = 0
        for (let i = 0; i < cuerpos.length; i++) {
            // En hora universal, con GMT 0. Longitud, latitud y altura: el centro de Buenos Aires
            let j = JSON.parse(swe.getBodiePosJson(cuerpos[i][1], d.getUTCFullYear(), d.getUTCMonth() + 1, d.getUTCDate(),
                                                   d.getUTCHours(), d.getUTCMinutes(), 0, -58.38, -34.6, 25))
            if (j.gdec === undefined) { fallas++; L.push(cuerpos[i][0] + ": no se pudo calcular"); continue }
            L.push(cuerpos[i][0] + ": " + j.rsgdeg + "° " + dos(j.mdeg) + "' de " + signos[j.is] + (j.isRetro ? ", retrógrado" : ""))
        }
        L.push(proxima("lunas_nuevas", "Luna nueva"))
        L.push(proxima("lunas_llenas", "Luna llena"))
        filas = L
        if (cargador.deLaApk)
            estado = "Funciona, pero con la copia que trae la APK. El plugin no se pudo usar: " + plugins.error
        else if (fallas > 0 || swe.getSwePath() === "")
            estado = "El plugin cargó, pero faltan archivos de efemérides."
        else
            estado = "¡Funciona! Plugin " + plugins.version(cargador.nombre) + ", Swiss Ephemeris " + swe.versionSwe()
    }
    function proxima(clave, nombre) {
        let ahora = Date.now()
        for (let a = new Date().getUTCFullYear(), k = 0; k < 2; k++) {
            let L = JSON.parse(cargador.swe.getLunarEvents(a + k, 0))[clave]
            for (let i = 0; i < L.length; i++) {
                let f = new Date(Date.UTC(L[i].a, L[i].m - 1, L[i].d, L[i].h, L[i].min))
                if (f.getTime() > ahora)
                    return "Próxima " + nombre.toLowerCase() + ": " + f.getDate() + "/" + (f.getMonth() + 1) + "/" + f.getFullYear()
                           + " a las " + dos(f.getHours()) + ":" + dos(f.getMinutes())
            }
        }
        return nombre + ": no se pudo calcular"
    }

    component Boton: Rectangle {
        id: boton
        property string texto: ""
        signal tocado()
        width: parent ? parent.width : 100
        height: app.fs * 2.6
        radius: app.fs * 0.3
        color: zona.pressed ? 'white' : 'black'
        border.color: 'white'
        border.width: 2
        Text {
            anchors.centerIn: parent
            text: boton.texto
            color: zona.pressed ? 'black' : 'white'
            font.pixelSize: app.fs
            font.bold: true
            Accessible.ignored: true
        }
        MouseArea { id: zona; anchors.fill: parent; onClicked: boton.tocado() }
        Accessible.role: Accessible.Button
        Accessible.name: texto
        Accessible.onPressAction: boton.tocado()
    }
    component Linea: Text {
        width: parent ? parent.width : 100
        color: 'white'
        font.pixelSize: app.fs
        font.bold: true
        wrapMode: Text.Wrap
        Accessible.role: Accessible.StaticText
        Accessible.name: text
    }

    Flickable {
        anchors.fill: parent
        anchors.margins: app.fs
        contentWidth: width
        contentHeight: col.implicitHeight
        clip: true
        Column {
            id: col
            width: parent.width
            topPadding: app.fs * 2
            bottomPadding: app.fs * 2
            spacing: app.fs * 0.7
            Linea { text: app.estado; font.pixelSize: app.fs * 1.2 }
            Repeater {
                model: app.filas
                delegate: Linea { required property string modelData; text: modelData }
            }
            Boton { texto: "CALCULAR DE NUEVO"; onTocado: cargador.cargar() }
            Boton { texto: "CERRAR"; onTocado: Qt.quit() }
        }
    }
}
