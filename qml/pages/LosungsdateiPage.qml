import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Pickers 1.0

Page {
    id: losungsdateiPage
    allowedOrientations: Orientation.All

    property int currentYear
    property var onFileChosen: null

    Component {
        id: filePickerPage
        FilePickerPage {
            title: qsTr("XML Datei wählen")
            nameFilters: [ '*.xml' ]
            onSelectedContentPropertiesChanged: {
                if (onFileChosen)
                    onFileChosen(selectedContentProperties.filePath)
                pageStack.pop()
            }
        }
    }

    Connections {
        target: downloadManager
        onFinished: {
            if (onFileChosen)
                onFileChosen(xmlFilePath)
            idStatusLabel.color = Theme.primaryColor
            idStatusLabel.text = qsTr("Gespeichert: ") + xmlFilePath
        }
        onDownloadError: {
            idStatusLabel.color = Theme.errorColor
            idStatusLabel.text = qsTr("Fehler: ") + message
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        VerticalScrollDecorator {}

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingSmall

            PageHeader {
                title: qsTr("Losungsdatei")
            }

            SectionHeader {
                text: qsTr("Herunterladen")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                text: qsTr("Lädt die Losungsdatei direkt von losungen.de herunter und wählt sie automatisch aus.")
            }

            Item { width: parent.width; height: Theme.paddingSmall }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Jahrgang %1").arg(currentYear)
                enabled: !downloadManager.busy
                onClicked: downloadManager.download(currentYear)
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Jahrgang %1").arg(currentYear + 1)
                enabled: !downloadManager.busy
                onClicked: downloadManager.download(currentYear + 1)
            }

            Item { width: parent.width; height: Theme.paddingMedium }

            BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                size: BusyIndicatorSize.Medium
                visible: downloadManager.busy
                running: downloadManager.busy
            }

            ProgressBar {
                width: parent.width
                visible: downloadManager.busy
                value: downloadManager.progress / 100.0
                label: downloadManager.status
            }

            Label {
                id: idStatusLabel
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                visible: !downloadManager.busy && text !== ""
            }

            Item { width: parent.width; height: Theme.paddingLarge }

            SectionHeader {
                text: qsTr("Manuell auswählen")
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Datei wählen")
                onClicked: pageStack.push(filePickerPage)
            }

            Item { width: parent.width; height: Theme.paddingLarge }
        }
    }
}
