import QtQuick 2.6
import Sailfish.Silica 1.0
import org.tplabs.losungen 1.0

Page {
    id: settingsPage
    allowedOrientations: Orientation.All

    property DownloadManager downloader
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
                enabled: !downloader.busy
                onClicked: downloader.download(currentYear)
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Jahrgang %1 herunterladen").arg(currentYear + 1)
                enabled: !downloader.busy
                onClicked: downloader.download(currentYear + 1)
            }

            Item { width: parent.width; height: Theme.paddingLarge }

            BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                size: BusyIndicatorSize.Medium
                visible: downloader.busy
                running: downloader.busy
            }

            ProgressBar {
                width: parent.width
                visible: downloader.busy
                value: downloader.progress / 100.0
                label: downloader.status
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                visible: !downloader.busy && downloader.status !== ""
                text: downloader.status
            }

            Item { width: parent.width; height: Theme.paddingLarge }
        }
    }
}
