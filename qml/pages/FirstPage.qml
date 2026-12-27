import QtQuick 2.6
import Sailfish.Silica 1.0
import QtQuick.XmlListModel 2.0
import Sailfish.Pickers 1.0
import QtQuick.LocalStorage 2.0
import Sailfish.Share 1.0



Page {
    id: page
    allowedOrientations: Orientation.All

    property string selectedFile : "none"
    property var nowIsTime
    property var nowIsTimeWeekday
    property int nowIsTimeYear : 0
    property int parsedTimeYear : 0
    property int dayIndex : 0
    property var nowIsDate
    property string setDate : "none"
    property bool isToday : true
    property string downloadStatus : ""
    property bool downloadError : false
    property int downloadYear : 0
    // Proxy properties so the SilicaListView header can reach downloadManager
    // (ListView header runs in an isolated context where named ids are not in scope)
    property bool dmBusy: downloadManager.busy
    property int dmProgress: downloadManager.progress
    property string dmStatus: downloadManager.status


    function loadYear(year) {
        downloadStatus = ""
        downloadYear = year
        downloadManager.download(year)
    }

    // the new day slides in from the side it lies on: 1 later, -1 earlier, 0 no movement
    property int slideFrom : 0

    function changeDay(direction) {
        slideFrom = direction
        whatTimeIsItNowStart(direction > 0 ? "+1" : "-1")
    }

    function pickFile() {
        pageStack.push(filePickerPage)
    }

    // "/" and "#" mark italic and bold print in the yearly file
    function plainText(raw) {
        return raw.split("#").join("").split("/").join("")
    }

    function copyVerse(verse, reference) {
        Clipboard.text = verse + "\n" + reference
        Notices.show(qsTr("In Zwischenablage kopiert"), Notice.Short, Notice.Center)
    }

    function shareVerse(verse, reference) {
        var text = verse + "\n" + reference
        // status and linkTitle: what jolla-notes passes along for some targets
        shareAction.resources = [{ "data": text, "name": reference + ".txt", "type": "text/plain",
                                   "status": text, "linkTitle": reference }]
        shareAction.trigger()
    }

    ShareAction {
        id: shareAction
        title: qsTr("Text teilen")
        mimeType: "text/plain"
    }

    Connections {
        target: app
        onFontScaleChanged: saveScaleTimer.restart()
    }

    // two fingers change the size many times a second: store the last one only
    Timer {
        id: saveScaleTimer
        interval: 500
        onTriggered: storageItem.set("fontScale", app.fontScale)
    }

    Component.onCompleted: {
        selectedFile = storageItem.get("infoFilepath", "none")
        var scale = parseFloat(storageItem.get("fontScale", "1"))
        app.fontScale = scale >= 0.7 && scale <= 2.0 ? scale : 1.0
        whatTimeIsItNowStart(setDate)
    }


    Item {
        id: storageItem
        function getDatabase() {
           return storageItem.LocalStorage.openDatabaseSync("Losungen", "0.1", "LosungenDatabase", 100);
        }
        function set(setting, value) {
          var db = getDatabase();
          var res = "";
           db.transaction(function(tx) {
             tx.executeSql('CREATE TABLE IF NOT EXISTS settings(setting TEXT UNIQUE, value TEXT)');
            var rs = tx.executeSql('INSERT OR REPLACE INTO settings VALUES (?,?);', [setting,value]);
              if (rs.rowsAffected > 0) {
               res = "OK";
              } else {
               res = "Error";
              }
            }
           );
           return res;
        }
        function get(setting, default_value) {
           var db = getDatabase();
           var res="";
           try {
            db.transaction(function(tx) {
             var rs = tx.executeSql('SELECT value FROM settings WHERE setting=?;', [setting]);
              if (rs.rows.length > 0) {
               res = rs.rows.item(0).value;
              } else {
               res = default_value;
              }
            })
           } catch (err) {
            // console.log("Database " + err);
            res = default_value;
           };
           return res
        }
    }
    XmlListModel {
        id: xmlModelParser_Losungen
        source: selectedFile
        query: "/FreeXml/Losungen["+ dayIndex +"]"
        XmlRole { name: "datum";     query: "Datum/string()" }
        XmlRole { name: "losungstext";  query: "Losungstext/string()" }
        XmlRole { name: "losungsvers";      query: "Losungsvers/string()" }
        XmlRole { name: "lehrtext";   query: "Lehrtext/string()" }
        XmlRole { name: "lehrtextvers";   query: "Lehrtextvers/string()" }
        XmlRole { name: "sonntagname";   query: "Sonntag/string()" }

        onStatusChanged: {
            if (status !== XmlListModel.Loading && page.slideFrom !== 0) {
                slideIn.from = page.slideFrom * page.width / 4
                page.slideFrom = 0
                slideAnimation.restart()
            }
            if (status === XmlListModel.Ready) {
                if (count === 0)
                    return
                parsedTimeYear = parseInt(new Date(xmlModelParser_Losungen.get(0).datum).toLocaleDateString(Qt.locale("de_DE"), "yyyy")) // weekday "dddd"
                // remembered per year, so changing the year finds its file again
                if (parsedTimeYear > 0)
                    storageItem.set("file_" + parsedTimeYear, selectedFile)
            }
        }
    }
    Component {
       id: filePickerPage
       FilePickerPage {
           title: qsTr("XML Datei wählen")
           nameFilters: [ '*.xml' ]
           onSelectedContentPropertiesChanged: {
               page.selectedFile = selectedContentProperties.filePath
               storageItem.set("infoFilepath", selectedContentProperties.filePath)
           }
       }
    }
    Component {
        id: datePickerComponent
        DatePickerDialog {}
    }
    Connections {
        target: downloadManager
        onFinished: {
            if (page.downloadYear > 0)
                storageItem.set("file_" + page.downloadYear, xmlFilePath)
            // a file for another year waits until its year is shown
            if (page.downloadYear === page.nowIsTimeYear || page.selectedFile === "none") {
                page.selectedFile = xmlFilePath
                storageItem.set("infoFilepath", xmlFilePath)
            }
            downloadError = false
            downloadStatus = qsTr("Gespeichert: ") + xmlFilePath.split("/").pop()
            idStatusTimer.restart()
        }
        onDownloadError: {
            downloadError = true
            downloadStatus = qsTr("Fehler: ") + message
            idStatusTimer.restart()
        }
    }

    Timer {
        id: idStatusTimer
        interval: 10000
        running: false
        repeat: false
        onTriggered: {
            downloadStatus = ""
            downloadError = false
        }
    }

    ParallelAnimation {
        id: slideAnimation
        NumberAnimation { id: slideIn; target: slide; property: "x"; to: 0; duration: 200; easing.type: Easing.OutQuad }
        NumberAnimation { target: idLosungenListView; property: "opacity"; from: 0; to: 1; duration: 200 }
    }

    // two fingers change the text size
    PinchArea {
        id: pinch
        anchors.fill: parent
        property real startScale: 1.0
        onPinchStarted: startScale = app.fontScale
        onPinchUpdated: {
            var s = Math.round(startScale * pinch.scale * 20) / 20
            app.fontScale = Math.max(0.7, Math.min(2.0, s))
        }

        // Swiping to the left or right changes the day. There is nothing to
        // scroll sideways: the page follows the finger a little and, if it was
        // pulled far enough, the day changes when the finger is lifted.
        Flickable {
            id: swipe
            anchors.fill: parent
            contentWidth: width
            contentHeight: height
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.DragOverBounds
            interactive: selectedFile !== "none"
            onDraggingHorizontallyChanged: {
                if (!draggingHorizontally && Math.abs(contentX) > Theme.itemSizeExtraSmall)
                    page.changeDay(contentX > 0 ? 1 : -1)
            }

            SilicaListView {
                id: idLosungenListView
                width: swipe.width
                height: swipe.height
                transform: Translate { id: slide }

                ViewPlaceholder {
                    enabled: selectedFile === "none" && xmlModelParser_Losungen.status !== XmlListModel.Loading
                    text: qsTr("Losungsdatei festlegen")
                    hintText: qsTr("Lade den Jahrgang oder wähle in den Einstellungen eine XML-Datei.")

                    Button {
                        anchors {
                            top: parent.bottom
                            topMargin: Theme.paddingLarge
                            horizontalCenter: parent.horizontalCenter
                        }
                        enabled: !page.dmBusy
                        text: qsTr("Jahrgang %1 laden").arg(page.nowIsTimeYear)
                        onClicked: page.loadYear(page.nowIsTimeYear)
                    }
                }
                VerticalScrollDecorator {}
                PullDownMenu {
                    quickSelect: true

                    MenuItem {
                        text: qsTr("Über Losungen")
                        onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
                    }
                    MenuItem {
                        text: qsTr("Einstellungen")
                        onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"), { mainPage: page })
                    }
                    MenuItem {
                        // the year shown, or the next one when that is already loaded
                        readonly property int year: selectedFile !== "none" && parsedTimeYear === nowIsTimeYear
                                                    ? nowIsTimeYear + 1 : nowIsTimeYear
                        text: qsTr("Jahrgang %1 laden").arg(year)
                        enabled: !downloadManager.busy
                        onClicked: page.loadYear(year)
                    }
                    MenuItem {
                        text: qsTr("Heute")
                        visible: !page.isToday
                        onClicked: whatTimeIsItNowStart("none")
                    }
                }

                header: Column {
                    width: parent.width

                    ProgressBar {
                        width: parent.width
                        visible: page.dmBusy
                        height: page.dmBusy ? implicitHeight : 0
                        value: page.dmProgress / 100.0
                        label: page.dmStatus
                    }
                    Label {
                        x: Theme.horizontalPageMargin
                        width: parent.width - 2 * Theme.horizontalPageMargin
                        wrapMode: Text.Wrap
                        font.pixelSize: Theme.fontSizeSmall
                        color: page.downloadError ? Theme.errorColor : Theme.secondaryColor
                        visible: !page.dmBusy && page.downloadStatus !== ""
                        height: visible ? implicitHeight : 0
                        text: page.downloadStatus
                    }
                }

                model: xmlModelParser_Losungen
                delegate: Column {
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.paddingLarge
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.paddingLarge
                    spacing: Theme.paddingSmall
                    width: parent.width

                    SectionHeader {
                        id: idPageHeader
                        height: idTopHeaderDate.height

                        Row {
                            id: idTopHeaderDate
                            width: parent.width
                            anchors.top: parent.top
                            anchors.topMargin: Theme.paddingLarge * 2
                            anchors.left: parent.left
                            anchors.leftMargin: -Theme.paddingLarge * 1.9
                            anchors.right: parent.right
                            anchors.rightMargin: -Theme.paddingLarge  * 1.9

                            IconButton {
                                width: Theme.itemSizeMedium
                                anchors.verticalCenter: idLabelDateItem.top
                                anchors.verticalCenterOffset: idAdditionalInfo.height + idDaytimeInfo.height / 2
                                icon.source: "image://theme/icon-m-left?"
                                onClicked: {
                                    page.changeDay(-1)
                                }
                            }
                            Item {
                                id: idLabelDateItem
                                width: parent.width - 2*Theme.itemSizeMedium
                                height: idLabelDate.height

                                Column {
                                    id: idLabelDate
                                    width: parent.width

                                    Label {
                                        id: idAdditionalInfo
                                        width: parent.width
                                        horizontalAlignment: Text.AlignHCenter
                                        font.pixelSize: Theme.fontSizeSmall
                                        color: Theme.highlightColor
                                        text: nowIsTimeWeekday
                                    }
                                    Label {
                                        id: idDaytimeInfo
                                        width: parent.width
                                        horizontalAlignment: Text.AlignHCenter
                                        font.pixelSize: Theme.fontSizeLarge
                                        color: Theme.highlightColor
                                        text: nowIsTime
                                    }
                                    Label {
                                        id: idDayName
                                        visible: sonntagname !== ""
                                        width: parent.width
                                        color: Theme.highlightColor
                                        wrapMode: TextEdit.Wrap
                                        font.pixelSize: Theme.fontSizeSmall
                                        horizontalAlignment: Text.AlignHCenter
                                        text: sonntagname
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        var dialog = pageStack.push(datePickerComponent, {date: nowIsDate })
                                        dialog.accepted.connect( function () {
                                            whatTimeIsItNowStart(dialog.date)
                                        } )
                                    }
                                }
                            }
                            IconButton {
                                width: Theme.itemSizeMedium
                                anchors.verticalCenter: idLabelDateItem.top
                                anchors.verticalCenterOffset: idAdditionalInfo.height + idDaytimeInfo.height / 2
                                icon.source: "image://theme/icon-m-right?"
                                onClicked: {
                                    page.changeDay(1)
                                }
                            }
                        }
                    }
                    Item {
                        width: parent.width
                        height: Theme.itemSizeLarge
                    }

                    Label {
                        id: idHeadlineYearWarning
                        visible: (selectedFile !== "none") && (parsedTimeYear !== nowIsTimeYear)
                        width: parent.width
                        wrapMode: Text.Wrap
                        horizontalAlignment: Text.AlignHCenter
                        color: Theme.errorColor
                        font.pixelSize: Theme.fontSizeSmall
                        textFormat: Text.RichText
                        text: qsTr("Das gewünschte Datum befindet sich im Jahr ") + nowIsTimeYear + ". "
                              + qsTr("Angezeigt wird allerdings der Text für das Jahr ") + parsedTimeYear + qsTr(". ")
                    }
                    Button {
                        visible: idHeadlineYearWarning.visible
                        anchors.horizontalCenter: parent.horizontalCenter
                        enabled: !page.dmBusy
                        text: qsTr("Jahrgang %1 laden").arg(nowIsTimeYear)
                        onClicked: page.loadYear(nowIsTimeYear)
                    }
                    Item {
                        visible: (selectedFile !== "none") && (parsedTimeYear !== nowIsTimeYear)
                        width: parent.width
                        height: Theme.itemSizeSmall
                    }

                    VerseItem {
                        x: -Theme.paddingLarge
                        width: page.width
                        headline: qsTr("LOSUNG")
                        verse: page.plainText(losungstext)
                        reference: losungsvers
                        onCopy: page.copyVerse(verse, reference)
                        onShare: page.shareVerse(verse, reference)
                        onVerseChanged: textLosung = verse
                        onReferenceChanged: posLosung = reference
                    }
                    VerseItem {
                        x: -Theme.paddingLarge
                        width: page.width
                        headline: qsTr("LEHRTEXT")
                        verse: page.plainText(lehrtext)
                        reference: lehrtextvers
                        onCopy: page.copyVerse(verse, reference)
                        onShare: page.shareVerse(verse, reference)
                        onVerseChanged: textLehrtext = verse
                        onReferenceChanged: posLehrtext = reference
                    }

                    Item {
                        width: parent.width
                        height: Theme.itemSizeSmall
                    }
                }
            }

        }
    }

    function whatTimeIsItNowStart(setDate) {
        if (setDate === "none") {
            nowIsDate = new Date ()
        }
        else if (setDate === "+1") {
            nowIsDate = new Date ( nowIsDate.setDate(nowIsDate.getDate() + 1 ) )
        }
        else if (setDate === "-1") {
            nowIsDate = new Date ( nowIsDate.setDate(nowIsDate.getDate() - 1 ) )
        }
        else {
            nowIsDate = new Date (setDate)
        }
        nowIsTime = nowIsDate.toLocaleDateString(Qt.locale("de_DE"), "dd. MMMM yyyy")
        nowIsTimeWeekday = nowIsDate.toLocaleDateString(Qt.locale("de_DE"), "dddd")
        nowIsTimeYear = parseInt(nowIsDate.toLocaleDateString(Qt.locale("de_DE"), "yyyy"))
        isToday = nowIsDate.toDateString() === new Date().toDateString()
        var yearFile = storageItem.get("file_" + nowIsTimeYear, "")
        if (yearFile !== "" && yearFile !== selectedFile)
            selectedFile = yearFile
        var startDate = new Date(nowIsDate.getFullYear(), 0, 0)
        var diff = (nowIsDate - startDate) + ((startDate.getTimezoneOffset() - nowIsDate.getTimezoneOffset()) * 60 * 1000)
        var oneDay = 1000 * 60 * 60 * 24
        dayIndex = Math.floor(diff / oneDay)
    }
}
