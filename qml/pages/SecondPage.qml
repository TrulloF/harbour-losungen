import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: page

    // The effective value will be restricted by ApplicationWindow.allowedOrientations
    allowedOrientations: Orientation.All

    // Page content
    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        VerticalScrollDecorator {}

        Column {
            id: column
            x: Theme.paddingLarge
            width: parent.width - 2*x

            Label {
                width: parent.width
                height: Theme.itemSizeLarge
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: Theme.fontSizeLarge
                color: Theme.primaryColor
                text: qsTr("Losungen")
            }
            Item {
                width: parent.width
                height: Theme.paddingLarge
            }

            Image {
                width: parent.width
                height: Theme.itemSizeHuge
                source: "../cover/harbour-losungen.svg"
                sourceSize.width: height //Theme.itemSizeLarge
                sourceSize.height: height //Theme.itemSizeLarge
                fillMode: Image.PreserveAspectFit
            }
            Item {
                width: parent.width
                height: Theme.paddingLarge * 2.5
            }

            Label {
                x: Theme.paddingMedium
                width: parent.width - 2*x
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.fontSizeExtraSmall
                wrapMode: Text.Wrap
                text: qsTr("Losungen sind ermutigende und ermahnende Verse aus dem Alten Testament der Bibel. ")
                    + qsTr("Sie werden jährlich von der Brüdergemeine Herrnhut ausgelost und mit passenden Versen aus dem Neuen Testament ergänzt, dem sogenannten Lehrtext. ")
                    + qsTr("Diese inoffizielle App liest die Texte aus einer XML-Datei ein, welche unter ")
            }
            Label {
                x: Theme.paddingMedium
                width: parent.width - 2*x
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.fontSizeExtraSmall
                wrapMode: Text.Wrap
                text: "\n" + "www.losungen.de/download" + "\n"
                color: Theme.highlightColor
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        Qt.openUrlExternally("https://www.losungen.de/download")
                    }
                }
            }
            Label {
                x: Theme.paddingMedium
                width: parent.width - 2*x
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.fontSizeExtraSmall
                wrapMode: Text.Wrap
                text: qsTr("kostenfrei herunter geladen werden kann und jährlich aktualisiert wird. ")
                    + qsTr("Obwohl Gottes Wort keinerlei Genehmigung bedarf, verbleibt das Copyright der Losungen bei: ")
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
                text: "\n"+ "© Evangelische Brüder-Unität" + "\n" + "Herrnhuter Brüdergemeine " + "\n" + "www.herrnhuter.de" + "\n" + "www.losungen.de" + "\n"
            }
            Label {
                x: Theme.paddingMedium
                width: parent.width - 2*x
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.fontSizeExtraSmall
                wrapMode: Text.Wrap
                text: "\n" + qsTr("Diese App hingegen steht unter der freien GPL v3 Lizenz. Für Rückfragen, Dank oder Vorschläge kannst Du dich an folgende Adresse wenden: ")
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
                text: "\n"+ qsTr("Copyright © 2021 Tobias Planitzer")
                + "\n" + qsTr("tp.labs@protonmail.com")
            }
            Item {
                width: parent.width
                height: Theme.paddingLarge * 2.5
            }
        }

    }
}
