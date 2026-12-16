#include <QAccessible>
#include <QColor>
#include <QGuiApplication>
#include <QImage>
#include <QQmlContext>
#include <QQmlEngine>
#include <QStyleHints>
#include <QVariantMap>
#include <QtQuickTest/quicktest.h>

class ConsumerSetup : public QObject
{
    Q_OBJECT

public slots:
    void applicationAvailable()
    {
        // The keyboard tests expect Tab to reach every control. macOS limits
        // it to text fields unless the user enables keyboard navigation.
        QGuiApplication::styleHints()->setTabFocusBehavior(Qt::TabFocusAllControls);
    }

    void qmlEngineAvailable(QQmlEngine *engine)
    {
        engine->rootContext()->setContextProperty("consumerTest", this);
    }

public:
    // Set by CI where a CPU rasteriser stands in for the GPU.
    Q_INVOKABLE bool softwareRasterizer() const
    {
        return qEnvironmentVariableIsSet("KRELANTIS_UI_SOFTWARE_GL");
    }

    Q_INVOKABLE QColor pixelColor(const QImage &image, int x, int y) const
    {
        return image.pixelColor(x, y);
    }

    Q_INVOKABLE QVariantMap accessibleMetadata(QObject *item) const
    {
        const auto *accessible = QAccessible::queryAccessibleInterface(item);
        if (!accessible)
            return {};

        return {
            {QStringLiteral("role"), accessible->role()},
            {QStringLiteral("name"), accessible->text(QAccessible::Name)},
            {QStringLiteral("description"), accessible->text(QAccessible::Description)},
            {QStringLiteral("disabled"), static_cast<bool>(accessible->state().disabled)},
            {QStringLiteral("checkable"), static_cast<bool>(accessible->state().checkable)},
            {QStringLiteral("checked"), static_cast<bool>(accessible->state().checked)},
            {QStringLiteral("selected"), static_cast<bool>(accessible->state().selected)},
        };
    }
};

QUICK_TEST_MAIN_WITH_SETUP(krelantis_ui_consumer, ConsumerSetup)

#include "main.moc"
