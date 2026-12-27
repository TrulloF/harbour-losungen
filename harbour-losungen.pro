TARGET = harbour-losungen

CONFIG += sailfishapp

# The version lives only in the spec (Version:). qmake runs in the build
# engine, so it can read the spec from the source tree (shown on the About page).
APP_VERSION = $$system("grep -m1 '^Version:' $$_PRO_FILE_PWD_/rpm/harbour-losungen.spec | tr -s ' ' | cut -d' ' -f2 | tr -cd '[:alnum:].'")
isEmpty(APP_VERSION): error("Could not read Version: from rpm/harbour-losungen.spec")
DEFINES += APP_VERSION=\\\"$$APP_VERSION\\\"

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
    qml/pages/AboutPage.qml \
    qml/pages/SettingsPage.qml \
    qml/pages/VerseItem.qml \
    rpm/harbour-losungen.changes.in \
    rpm/harbour-losungen.spec \
    rpm/harbour-losungen.yaml \
    translations/*.ts \
    harbour-losungen.desktop

SAILFISHAPP_ICONS = 86x86 108x108 128x128 172x172

CONFIG += sailfishapp_i18n

TRANSLATIONS += translations/harbour-losungen-de.ts \
    translations/harbour-losungen-en.ts
