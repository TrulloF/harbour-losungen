#include <sailfishapp.h>
#include <QtQuick>
#include "downloadmanager.h"

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> app(SailfishApp::application(argc, argv));
    QScopedPointer<QQuickView> view(SailfishApp::createView());

    qmlRegisterType<DownloadManager>("org.tplabs.losungen", 1, 0, "DownloadManager");

    view->show();
    return app->exec();
}
