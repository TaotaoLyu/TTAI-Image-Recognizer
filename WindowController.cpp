#include "WindowController.h"

#include <QCoreApplication>

WindowController::WindowController(QObject *parent)
    : QObject(parent)
{
}

void WindowController::setWindow(QWindow *window)
{
    m_window = window;
}

void WindowController::minimizeAfterAnimation()
{
    if (!m_window)
        return;

    m_window->showMinimized();
}

void WindowController::closeAfterAnimation()
{
    QCoreApplication::quit();
}
