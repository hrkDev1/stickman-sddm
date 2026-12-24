
#include <QAbstractListModel>
#include <QCoreApplication>
#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QHash>
#include <QQuickView>
#include <QQmlContext>
#include <QQmlError>
#include <QUrl>
#include <QStringList>
#include <QDebug>
#include <utility>

class MockListModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(int lastIndex READ lastIndex CONSTANT)

public:
    explicit MockListModel(QStringList items,
                           int lastIndex = 0,
                           QObject *parent = nullptr)
        : QAbstractListModel(parent),
          m_items(std::move(items)),
          m_lastIndex(lastIndex) {}

    int rowCount(const QModelIndex &parent = QModelIndex()) const override {
        return parent.isValid() ? 0 : m_items.size();
    }

    QVariant data(const QModelIndex &index,
                  int role = Qt::DisplayRole) const override {
        if (!index.isValid() ||
            index.row() < 0 ||
            index.row() >= m_items.size()) {
            return {};
        }

        if (role == Qt::DisplayRole || role == Qt::UserRole + 1) {
            return m_items.at(index.row());
        }

        return {};
    }

    QHash<int, QByteArray> roleNames() const override {
        return {
            {Qt::UserRole + 1, "name"}
        };
    }

    int lastIndex() const {
        return m_lastIndex;
    }

private:
    QStringList m_items;
    int m_lastIndex;
};


class MockSddm : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool canPowerOff READ canPowerOff CONSTANT)
    Q_PROPERTY(bool canReboot READ canReboot CONSTANT)

public:
    explicit MockSddm(QObject *parent = nullptr)
        : QObject(parent) {}

    bool canPowerOff() const {
        return true;
    }

    bool canReboot() const {
        return true;
    }

    Q_INVOKABLE void login(const QString &user,
                           const QString &password,
                           int sessionIndex) {
        Q_UNUSED(user)
        Q_UNUSED(sessionIndex)

        if (password == QLatin1String("wrong")) {
            emit loginFailed();
        } else {
            emit loginSucceeded();
        }
    }

    Q_INVOKABLE void powerOff() {
        QCoreApplication::quit();
    }

    Q_INVOKABLE void reboot() {
        QCoreApplication::quit();
    }

signals:
    void loginFailed();
    void loginSucceeded();
};


static QString findThemeRoot() {
    const QString appDir = QCoreApplication::applicationDirPath();

    const QStringList candidates = {
        appDir,
        appDir + QStringLiteral("/.."),
        appDir + QStringLiteral("/../.."),
        QDir::currentPath()
    };

    for (const QString &candidate : candidates) {
        const QString root = QDir(candidate).absolutePath();

        if (QFileInfo::exists(root + QStringLiteral("/main.qml"))) {
            return root;
        }
    }

    return appDir;
}


int main(int argc, char *argv[]) {
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);

    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("Stickman SDDM Demo"));

    MockListModel userModel({
        QStringLiteral("player"),
        QStringLiteral("cybernet"),
        QStringLiteral("guest")
    }, 0);

    MockListModel sessionModel({
        QStringLiteral("Hyprland"),
        QStringLiteral("Niri"),
        QStringLiteral("Sway"),
        QStringLiteral("Plasma"),
        QStringLiteral("GNOME"),
        QStringLiteral("i3"),
        QStringLiteral("XFCE"),
        QStringLiteral("River")
    }, 0);

    MockSddm sddm;

    QQuickView view;

    view.setTitle(
        QStringLiteral("Stickman SDDM Demo - click arena to fight")
    );

    view.setResizeMode(QQuickView::SizeRootObjectToView);
    view.resize(1280, 720);

    QQmlContext *ctx = view.rootContext();

    ctx->setContextProperty(QStringLiteral("userModel"), &userModel);
    ctx->setContextProperty(QStringLiteral("sessionModel"), &sessionModel);
    ctx->setContextProperty(QStringLiteral("sddm"), &sddm);

    const QString themeRoot = findThemeRoot();

    const QUrl mainQml = QUrl::fromLocalFile(
        themeRoot + QStringLiteral("/main.qml")
    );

    view.setSource(mainQml);

    if (view.status() == QQuickView::Error) {
        for (const QQmlError &err : view.errors()) {
            qWarning().noquote() << err.toString();
        }

        return 1;
    }

    view.show();

    return app.exec();
}

#include "main.moc"