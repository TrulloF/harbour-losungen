TARGET = harbour-losungen

CONFIG += sailfishapp

QT += network gui-private

QMAKE_LFLAGS += -rdynamic

SOURCES += src/harbour-losungen.cpp \
    src/downloadmanager.cpp

HEADERS += src/downloadmanager.h

RESOURCES += src/certs.qrc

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

TRANSLATIONS += translations/harbour-losungen-de.ts \
    translations/harbour-losungen-en.ts
