// criticality-boot/sddm/input/touchpadswipe.h
// SPDX-License-Identifier: MIT
#pragma once

#include <QPointF>
#include <QQuickItem>
#include <QtQml/qqmlregistration.h>

// Multi-finger touchpad swipes for QML. Qt turns a Wayland
// zwp_pointer_gestures_v1 swipe into native gesture events (Begin, Pan
// updates, End), but no Qt Quick handler takes Pan gestures, so this item
// does. Fill the window with it: it accepts only swipes with `fingers`
// fingers and lets every other event through.
class TouchpadSwipe : public QQuickItem
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int fingers READ fingers WRITE setFingers NOTIFY fingersChanged)
    Q_PROPERTY(bool active READ active NOTIFY activeChanged)
    Q_PROPERTY(QPointF delta READ delta NOTIFY deltaChanged)

public:
    explicit TouchpadSwipe(QQuickItem *parent = nullptr);

    int fingers() const { return m_fingers; }
    void setFingers(int fingers);
    bool active() const { return m_active; }
    // finger travel since the swipe began, in the compositor's pointer units
    QPointF delta() const { return m_delta; }

Q_SIGNALS:
    void fingersChanged();
    void activeChanged();
    void deltaChanged();
    void started();     // emitted before active and delta change
    // also sent for cancelled swipes: Qt doesn't tell them apart
    void finished(QPointF delta);

protected:
    bool event(QEvent *event) override;

private:
    int m_fingers = 3;
    bool m_active = false;
    QPointF m_delta;
};
