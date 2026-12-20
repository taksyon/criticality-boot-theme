// criticality-boot/sddm/input/touchpadswipe.cpp
// SPDX-License-Identifier: MIT
#include "touchpadswipe.h"

#include <QNativeGestureEvent>

TouchpadSwipe::TouchpadSwipe(QQuickItem *parent)
    : QQuickItem(parent)
{
    // gestures only: mouse and touch fall through to the items below
    setAcceptedMouseButtons(Qt::NoButton);
    setAcceptTouchEvents(false);
}

void TouchpadSwipe::setFingers(int fingers)
{
    if (fingers == m_fingers)
        return;
    m_fingers = fingers;
    Q_EMIT fingersChanged();
}

bool TouchpadSwipe::event(QEvent *event)
{
    if (event->type() != QEvent::NativeGesture)
        return QQuickItem::event(event);

    auto *gesture = static_cast<QNativeGestureEvent *>(event);
    switch (gesture->gestureType()) {
    case Qt::BeginNativeGesture:
        if (gesture->fingerCount() != m_fingers)
            break;
        m_active = true;
        m_delta = {};
        // started first, so handlers can note where the swipe began before
        // the property changes reach them
        Q_EMIT started();
        Q_EMIT activeChanged();
        Q_EMIT deltaChanged();
        event->accept();
        return true;
    case Qt::PanNativeGesture:
        if (!m_active)
            break;
        m_delta += gesture->delta();
        Q_EMIT deltaChanged();
        event->accept();
        return true;
    case Qt::EndNativeGesture:
        if (!m_active)
            break;
        m_active = false;
        Q_EMIT activeChanged();
        Q_EMIT finished(m_delta);
        event->accept();
        return true;
    default:
        break;
    }
    event->ignore();
    return false;
}
