#include "downloadmanager.h"
#include <QNetworkRequest>
#include <QStandardPaths>
#include <QDir>
#include <QProcess>

DownloadManager::DownloadManager(QObject *parent)
    : QObject(parent)
    , m_manager(new QNetworkAccessManager(this))
{
}

DownloadManager::~DownloadManager()
{
    cancel();
}

void DownloadManager::download(int year)
{
    if (m_busy)
        return;

    m_year = year;
    QString dataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(dataDir);
    m_zipPath = dataDir + QString("/Losung_%1_XML.zip").arg(year);

    m_file = new QFile(m_zipPath);
    if (!m_file->open(QIODevice::WriteOnly)) {
        delete m_file;
        m_file = nullptr;
        emit downloadError(tr("Temporäre Datei konnte nicht erstellt werden."));
        return;
    }

    setBusy(true);
    setProgress(0);
    setStatus(tr("Herunterladen..."));

    QUrl url(QString("https://www.losungen.de/fileadmin/media-losungen/download/Losung_%1_XML.zip").arg(year));
    QNetworkRequest request(url);
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute,
                         QNetworkRequest::NoLessSafeRedirectPolicy);

    m_reply = m_manager->get(request);
    connect(m_reply, &QNetworkReply::downloadProgress, this, &DownloadManager::onDownloadProgress);
    connect(m_reply, &QNetworkReply::readyRead, this, &DownloadManager::onReadyRead);
    connect(m_reply, &QNetworkReply::finished, this, &DownloadManager::onFinished);
}

void DownloadManager::cancel()
{
    if (m_reply) {
        m_reply->abort();
        m_reply->deleteLater();
        m_reply = nullptr;
    }
    if (m_file) {
        m_file->close();
        m_file->remove();
        delete m_file;
        m_file = nullptr;
    }
    if (m_busy) {
        setStatus(tr("Abgebrochen."));
        setBusy(false);
    }
}

void DownloadManager::onDownloadProgress(qint64 received, qint64 total)
{
    if (total > 0)
        setProgress(static_cast<int>(received * 100 / total));
}

void DownloadManager::onReadyRead()
{
    if (m_file)
        m_file->write(m_reply->readAll());
}

void DownloadManager::onFinished()
{
    m_reply->deleteLater();

    if (m_reply->error() != QNetworkReply::NoError) {
        QString errMsg = m_reply->errorString();
        m_reply = nullptr;
        if (m_file) {
            m_file->close();
            m_file->remove();
            delete m_file;
            m_file = nullptr;
        }
        setStatus(tr("Fehler: ") + errMsg);
        setBusy(false);
        emit downloadError(errMsg);
        return;
    }

    m_reply = nullptr;
    m_file->close();
    delete m_file;
    m_file = nullptr;

    setStatus(tr("Entpacken..."));
    extractZip(m_zipPath, m_year);
}

void DownloadManager::extractZip(const QString &zipPath, int year)
{
    QString destDir = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation)
                      + QString("/losungen/%1").arg(year);
    QDir().mkpath(destDir);

    QProcess process;
    // -o overwrite, -j junk paths (extract flat), *.xml only
    process.start("/usr/bin/unzip", {"-o", "-j", zipPath, "*.xml", "-d", destDir});

    if (!process.waitForFinished(30000)) {
        process.kill();
        QFile::remove(zipPath);
        setStatus(tr("Entpacken fehlgeschlagen (Timeout)."));
        setBusy(false);
        emit downloadError(tr("Extraction timed out"));
        return;
    }

    QFile::remove(zipPath);

    if (process.exitCode() != 0 && process.exitCode() != 1) {
        // unzip exit code 1 = warnings but OK; >1 = real error
        setStatus(tr("Entpacken fehlgeschlagen."));
        setBusy(false);
        emit downloadError(tr("unzip exited with code %1").arg(process.exitCode()));
        return;
    }

    QStringList xmlFiles = QDir(destDir).entryList({"*.xml"}, QDir::Files);
    if (xmlFiles.isEmpty()) {
        setStatus(tr("Keine XML-Datei gefunden."));
        setBusy(false);
        emit downloadError(tr("No XML file found after extraction"));
        return;
    }

    QString xmlPath = destDir + "/" + xmlFiles.first();
    setProgress(100);
    setStatus(tr("Gespeichert: ") + xmlPath);
    setBusy(false);
    emit finished(xmlPath);
}

void DownloadManager::setBusy(bool busy)
{
    if (m_busy != busy) {
        m_busy = busy;
        emit busyChanged();
    }
}

void DownloadManager::setProgress(int progress)
{
    if (m_progress != progress) {
        m_progress = progress;
        emit progressChanged();
    }
}

void DownloadManager::setStatus(const QString &status)
{
    if (m_status != status) {
        m_status = status;
        emit statusChanged();
    }
}
