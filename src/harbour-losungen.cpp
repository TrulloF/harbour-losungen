#ifdef QT_QML_DEBUG
#include <QtQuick>
#endif

#include <sailfishapp.h>
#include <QQuickView>
#include <QQmlContext>
#include "downloadmanager.h"

Q_DECL_EXPORT int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> app(SailfishApp::application(argc, argv));
    QScopedPointer<QQuickView> view(SailfishApp::createView());

    view->setSource(SailfishApp::pathToMainQml());

    DownloadManager *dm = new DownloadManager(app.data());
    view->rootContext()->setContextProperty("downloadManager", dm);

    view->showFullScreen();
    return app->exec();
}
