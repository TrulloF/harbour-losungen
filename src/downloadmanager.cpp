#include "downloadmanager.h"
#include <QNetworkRequest>
#include <QSslCertificate>
#include <QSslSocket>
#include <QStandardPaths>
#include <QDir>
#include <QtGui/private/qzipreader_p.h>

DownloadManager::DownloadManager(QObject *parent)
    : QObject(parent)
    , m_manager(new QNetworkAccessManager(this))
{
    // losungen.de omits its intermediate certificate; add the bundled
    // Let's Encrypt intermediates so the chain reaches the system root.
    m_sslConfig = QSslConfiguration::defaultConfiguration();
    m_sslConfig.setCaCertificates(QSslSocket::systemCaCertificates()
        + QSslCertificate::fromPath(":/certs/letsencrypt-intermediates.pem"));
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
    request.setAttribute(QNetworkRequest::FollowRedirectsAttribute, true);
    request.setSslConfiguration(m_sslConfig);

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
        QString errMsg;
        if (m_reply->error() == QNetworkReply::ContentNotFoundError) {
            errMsg = tr("Jahresdatei %1 noch nicht verfügbar.").arg(m_year);
        } else {
            errMsg = m_reply->errorString();
        }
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
    extractZip(m_zipPath);
}

void DownloadManager::extractZip(const QString &zipPath)
{
    QString destDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(destDir);

    QZipReader zip(zipPath);
    if (!zip.isReadable()) {
        QFile::remove(zipPath);
        setStatus(tr("Entpacken fehlgeschlagen."));
        setBusy(false);
        emit downloadError(tr("ZIP-Datei konnte nicht geöffnet werden."));
        return;
    }

    QString xmlPath;
    const auto entries = zip.fileInfoList();
    for (const QZipReader::FileInfo &fi : entries) {
        if (fi.filePath.endsWith(".xml", Qt::CaseInsensitive)) {
            QByteArray data = zip.fileData(fi.filePath);
            QString outPath = destDir + "/" + QFileInfo(fi.filePath).fileName();
            QFile out(outPath);
            if (out.open(QIODevice::WriteOnly)) {
                out.write(data);
                out.close();
                xmlPath = outPath;
                break;
            }
        }
    }
    zip.close();
    QFile::remove(zipPath);

    if (xmlPath.isEmpty()) {
        setStatus(tr("Keine XML-Datei gefunden."));
        setBusy(false);
        emit downloadError(tr("Keine XML-Datei nach dem Entpacken gefunden."));
        return;
    }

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
