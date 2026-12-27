import QtQuick 2.0
import Sailfish.Silica 1.0
import "pages"

ApplicationWindow
{
    id: app

    property real fontScale: 1.0        // size of the texts; FirstPage loads and saves it

    initialPage: Component { FirstPage { } }
    property string textLosung
    property string textLehrtext
    property string posLosung
    property string posLehrtext
    cover: Qt.resolvedUrl("cover/CoverPage.qml")
    allowedOrientations: defaultAllowedOrientations
    _defaultPageOrientations: Orientation.All // pages are portrait only otherwise
}
