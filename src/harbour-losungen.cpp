#ifdef QT_QML_DEBUG
#include <QtQuick>
#endif

#include <sailfishapp.h>
#include <QGuiApplication>
#include <QQuickView>
#include <QQmlContext>
#include <QDebug>
#include "downloadmanager.h"

Q_DECL_EXPORT int main(int argc, char *argv[])
{
    qWarning() << "harbour-losungen: main() called";
    QScopedPointer<QGuiApplication> app(SailfishApp::application(argc, argv));
    QScopedPointer<QQuickView> view(SailfishApp::createView());

    DownloadManager *dm = new DownloadManager(app.data());
    view->rootContext()->setContextProperty("downloadManager", dm);
    qWarning() << "harbour-losungen: downloadManager context property set";

    view->setSource(SailfishApp::pathToMainQml());
    view->showFullScreen();
    return app->exec();
}
