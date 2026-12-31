# Plugin de Swiss Ephemeris para Runik (se carga en tiempo de ejecución).
# Compilar con el mismo Qt que Runik (6.11.1). Ver README.md
TEMPLATE = lib
CONFIG += plugin c++17 hide_symbols release
CONFIG -= debug debug_and_release
QT = core qml
TARGET = runikswe

HEADERS += src/plugin.h src/sweqml.h $$files(swisseph/*.h)
SOURCES += src/plugin.cpp src/sweqml.cpp $$files(swisseph/*.c)
INCLUDEPATH += swisseph

# Swiss Ephemeris (AGPL 3: ver README.md)
DEFINES += USE_QUICK_SORT
QMAKE_CFLAGS += -w -std=gnu17

# Las APK de Runik hasta la v1.12.29.1 traen su propia copia de la biblioteca: que no se mezclen
QMAKE_CFLAGS += -fvisibility=hidden
QMAKE_LFLAGS += -Wl,-Bsymbolic

OTHER_FILES += plugin.json README.md compilar.sh main.qml CargadorSwe.qml

android {
    # Páginas de 16k (Android 15/16), igual que Runik
    QMAKE_LFLAGS += -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384
}
