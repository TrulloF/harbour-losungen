import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    anchors.fill: parent
    property var helperCounter : 0

    Image {
        id: idImage
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Theme.paddingMedium * 1.5
        source: "harbour-losungen.svg"
        width: Theme.iconSizeMedium
        fillMode: Image.PreserveAspectFit
        height: Theme.iconSizeMedium
    }


    Label {
        id: idLabelLosung
        visible: (helperCounter === 0)
        x: Theme.paddingMedium
        width: parent.width - 2 * Theme.paddingMedium
        height: parent.height - idImage.height *2.75
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: Theme.paddingMedium
        anchors.horizontalCenter: parent.horizontalCenter
        elide: Text.ElideRight
        font.pixelSize: Theme.fontSizeTiny
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: TextEdit.Wrap
        text: textLosung + "\n" + posLosung
        Rectangle {
            anchors.fill: parent
            color: "transparent"
        }
    }

    Label {
        id: idLabelLehrtext
        visible: (helperCounter === 1)
        x: Theme.paddingMedium
        width: parent.width - 2 * Theme.paddingMedium
        height: parent.height - idImage.height *2.75
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: Theme.paddingMedium
        anchors.horizontalCenter: parent.horizontalCenter
        elide: Text.ElideRight
        font.pixelSize: Theme.fontSizeTiny
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: TextEdit.Wrap
        text: textLehrtext + "\n" + posLehrtext
    }

    CoverActionList {
        id: coverAction
        CoverAction {
            iconSource: "image://theme/icon-cover-transfers"
            onTriggered: {
                if (helperCounter === 0) {
                    helperCounter = 1
                }
                else {
                    helperCounter = 0
                }
            }
        }
    }
}
