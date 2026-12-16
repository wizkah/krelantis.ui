#include <QCoreApplication>
#include <QDir>
#include <QGuiApplication>
#include <QQmlApplicationEngine>

#include <cstdlib>

int main(int argc, char *argv[])
{
    const QGuiApplication app(argc, argv);
    QCoreApplication::setApplicationName(QStringLiteral("krelantis::ui Gallery"));

    QQmlApplicationEngine engine;
    // Both the build and install trees put the QML import root next to bin.
    engine.addImportPath(QDir(QCoreApplication::applicationDirPath()).filePath("../qml"));
    engine.loadFromModule("KrelantisGallery", "Main");
    if (engine.rootObjects().isEmpty())
        return EXIT_FAILURE;

    return app.exec();
}
