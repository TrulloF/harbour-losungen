import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: settingsPage
    allowedOrientations: Orientation.All

    property int currentYear

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        VerticalScrollDecorator {}

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingSmall

            PageHeader {
                title: qsTr("Einstellungen")
            }

            SectionHeader {
                text: qsTr("Losungsdatei herunterladen")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                text: qsTr("Die Losungsdatei wird von losungen.de heruntergeladen und im Download-Ordner gespeichert. Nach dem Download wird sie automatisch geladen.")
            }

            Item { width: parent.width; height: Theme.paddingMedium }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Jahrgang %1 herunterladen").arg(currentYear)
                enabled: !downloadManager.busy
                onClicked: downloadManager.download(currentYear)
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Jahrgang %1 herunterladen").arg(currentYear + 1)
                enabled: !downloadManager.busy
                onClicked: downloadManager.download(currentYear + 1)
            }

            Item { width: parent.width; height: Theme.paddingLarge }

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
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                visible: !downloadManager.busy && downloadManager.status !== ""
                text: downloadManager.status
            }

            Item { width: parent.width; height: Theme.paddingLarge }
        }
    }
}
