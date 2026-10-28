#ifndef DOWNLOADMANAGER_H
#define DOWNLOADMANAGER_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QFile>
#include <QSslConfiguration>

class DownloadManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
    Q_PROPERTY(int progress READ progress NOTIFY progressChanged)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)

public:
    explicit DownloadManager(QObject *parent = nullptr);
    ~DownloadManager();

    bool busy() const { return m_busy; }
    int progress() const { return m_progress; }
    QString status() const { return m_status; }

    Q_INVOKABLE void download(int year);
    Q_INVOKABLE void cancel();

signals:
    void busyChanged();
    void progressChanged();
    void statusChanged();
    void finished(const QString &xmlFilePath);
    void downloadError(const QString &message);

private slots:
    void onDownloadProgress(qint64 received, qint64 total);
    void onReadyRead();
    void onFinished();

private:
    void extractZip(const QString &zipPath);
    void setBusy(bool busy);
    void setProgress(int progress);
    void setStatus(const QString &status);

    QNetworkAccessManager *m_manager;
    QSslConfiguration m_sslConfig;
    QNetworkReply *m_reply = nullptr;
    QFile *m_file = nullptr;
    bool m_busy = false;
    int m_progress = 0;
    QString m_status;
    int m_year = 0;
    QString m_zipPath;
};

#endif // DOWNLOADMANAGER_H
