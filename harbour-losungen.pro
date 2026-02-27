TARGET = harbour-losungen

CONFIG += sailfishapp

SOURCES += src/harbour-losungen.cpp

DISTFILES += qml/harbour-losungen.qml \
    qml/cover/CoverPage.qml \
    qml/cover/harbour-losungen.svg \
    qml/pages/FirstPage.qml \
    qml/pages/SecondPage.qml \
    rpm/harbour-losungen.changes.in \
    rpm/harbour-losungen.spec \
    rpm/harbour-losungen.yaml \
    translations/*.ts \
    harbour-losungen.desktop

SAILFISHAPP_ICONS = 86x86 108x108 128x128 172x172

CONFIG += sailfishapp_i18n

TRANSLATIONS += translations/harbour-losungen-de.ts
