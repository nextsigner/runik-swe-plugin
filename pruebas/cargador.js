// node pruebas/cargador.js: qué hace CargadorSwe.qml en cada caso
const fs = require('fs'), path = require('path'), assert = require('assert'), vm = require('vm')
const src = fs.readFileSync(path.join(__dirname, '../CargadorSwe.qml'), 'utf8')
const f = n => src.match(new RegExp('^( *)function ' + n + '\\([\\s\\S]*?^\\1\\}', 'm'))[0]
const codigo = ['cargar', 'crear', 'sinPlugin', 'onInstalado', 'onProgreso'].map(f).join('\n')
function correr({ plugins = true, enDisco = false, baja = true, enApk = false }) {
    const pasos = []
    const c = { nombre: 'runik-swe-plugin', swe: null, deLaApk: false, descargando: false, texto: '',
        listo: () => pasos.push('listo'), fallo: e => pasos.push('fallo: ' + e),
        Qt: { createQmlObject: t => {
            if (t.startsWith('import swe') && !enApk) throw 'no está'
            return { tipo: t, setSwePath() {} } } } }
    c.r = c
    if (plugins) c.plugins = {
        cargar: () => enDisco,
        instalar: n => { c.onInstalado('otro-plugin', true, ''); c.onProgreso(n, 1048576, -1); pasos.push(c.texto); c.onInstalado(n, baja, baja ? '' : 'sin internet') } }
    vm.createContext(c); vm.runInContext(codigo, c)
    c.cargar()
    assert(!c.descargando)
    return pasos.join(' | ') + (c.deLaApk ? ' (apk)' : '')
}
const D = 'Descargando Swiss Ephemeris: 1.0 MB | '
assert.strictEqual(correr({ enDisco: true }), 'listo')
assert.strictEqual(correr({ enDisco: true, enApk: true }), 'listo')                 // manda el plugin
assert.strictEqual(correr({}), D + 'listo')                                         // lo descarga
assert.strictEqual(correr({ baja: false }), D + 'fallo: sin internet')
assert.strictEqual(correr({ baja: false, enApk: true }), D + 'listo (apk)')         // APK anterior
assert.strictEqual(correr({ plugins: false, enApk: true }), 'listo (apk)')
assert(correr({ plugins: false }).startsWith('fallo: Esta versión'))
console.log('cargador: bien')
