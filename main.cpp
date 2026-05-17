#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QVariantMap>

#include "ImageRecognizer.h"
#include "WindowController.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setWindowIcon(QIcon(":/logo.png"));

    QQmlApplicationEngine engine;
    ImageRecognizer imageRecognizer("EfficientNet-B0.onnx","imagenet_classes.txt");
    WindowController windowController;

    engine.setInitialProperties({
        {"imageRecognizer", QVariant::fromValue(&imageRecognizer)},
        {"windowController", QVariant::fromValue(&windowController)},
    });

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("TTAI", "Main");

    if (!engine.rootObjects().isEmpty()) {
        QObject *rootObject = engine.rootObjects().first();
        auto *window = qobject_cast<QWindow *>(rootObject);

        if (window)
            window->setIcon(QIcon(":/logo.png"));

        windowController.setWindow(window);
    }

    return QGuiApplication::exec();
}
