import QtQuick 2.0
import Sailfish.Silica 1.0

// A text with its headline and reference; press and hold to copy or share it.
ListItem {
    id: item

    property string headline
    property string verse
    property string reference

    signal copy
    signal share

    contentHeight: column.height + 2 * Theme.paddingMedium

    menu: Component {
        ContextMenu {
            MenuItem {
                text: qsTr("Kopieren")
                onClicked: item.copy()
            }
            MenuItem {
                text: qsTr("Teilen")
                onClicked: item.share()
            }
        }
    }

    Column {
        id: column
        x: Theme.paddingLarge
        y: Theme.paddingMedium
        width: parent.width - 2 * x
        spacing: Theme.paddingSmall

        Label {
            width: parent.width
            wrapMode: Text.Wrap
            color: Theme.highlightColor
            font.pixelSize: Theme.fontSizeSmall * app.fontScale
            text: item.headline
        }
        Label {
            width: parent.width
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            color: item.highlighted ? Theme.highlightColor : Theme.primaryColor
            font.pixelSize: Theme.fontSizeSmall * app.fontScale
            text: item.verse
        }
        Label {
            width: parent.width
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            color: item.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
            font.pixelSize: Theme.fontSizeSmall * app.fontScale
            text: item.reference
        }
    }
}
