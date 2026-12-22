import QtQuick 2.0
import Sailfish.Silica 1.0

// The same layout in all of our apps (github/CLAUDE.md, "About pages"): icon,
// name and version, what the app does, notes, then license and components.
Page {
    id: page

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader { title: qsTr("Über Losungen") }

            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                source: "/usr/share/icons/hicolor/172x172/apps/harbour-losungen.png"
                width: Theme.iconSizeExtraLarge
                height: width
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Losungen" + " " + appVersion
                font.pixelSize: Theme.fontSizeLarge
                color: Theme.highlightColor
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                color: Theme.highlightColor
                text: qsTr("Zeigt die Losungen und Lehrtexte der Herrnhuter Brüdergemeine. Losungen sind ermutigende und ermahnende Verse aus dem Alten Testament, die jährlich ausgelost und um einen passenden Lehrtext aus dem Neuen Testament ergänzt werden.")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryHighlightColor
                text: qsTr("Die Texte stehen in einer Jahresdatei, die die App kostenlos von www.losungen.de/download lädt.")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryHighlightColor
                text: qsTr("Copyright der Losungen: Evangelische Brüder-Unität – Herrnhuter Brüdergemeine (www.herrnhuter.de, www.losungen.de).")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                text: qsTr("Lizenz: GPLv3\nUrsprünglich von Tobias Planitzer (2021).")
            }
        }

        VerticalScrollDecorator {}
    }
}
