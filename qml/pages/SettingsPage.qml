import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page

    property Item mainPage

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        Column {
            id: column
            width: parent.width

            PageHeader { title: qsTr("Einstellungen") }

            Slider {
                width: parent.width
                label: qsTr("Schriftgröße")
                minimumValue: 70
                maximumValue: 200
                stepSize: 5
                value: Math.round(app.fontScale * 100)
                valueText: Math.round(value) + " %"
                onValueChanged: if (Math.abs(value / 100 - app.fontScale) > 0.001) app.fontScale = value / 100
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                visible: text !== ""
                wrapMode: Text.Wrap
                textFormat: Text.PlainText
                font.pixelSize: Theme.fontSizeSmall * app.fontScale
                text: textLosung
            }

            Item { width: 1; height: Theme.paddingMedium }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryHighlightColor
                text: qsTr("Tipp: Im Text lässt sich die Größe auch mit zwei Fingern ändern.")
            }

            SectionHeader { text: qsTr("Losungsdatei") }

            ValueButton {
                label: qsTr("Datei")
                value: page.mainPage && page.mainPage.selectedFile !== "none"
                       ? page.mainPage.selectedFile.split("/").pop() : qsTr("Auswählen")
                onClicked: page.mainPage.pickFile()
            }
        }

        VerticalScrollDecorator {}
    }
}
