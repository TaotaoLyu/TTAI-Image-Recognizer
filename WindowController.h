#pragma once

#include <QObject>
#include <QPointer>
#include <QWindow>

class WindowController : public QObject
{
    Q_OBJECT

public:
    explicit WindowController(QObject *parent = nullptr);

    void setWindow(QWindow *window);

    Q_INVOKABLE void minimizeAfterAnimation();
    Q_INVOKABLE void closeAfterAnimation();

    QPointer<QWindow> m_window;
};
