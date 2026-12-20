// criticality-boot/sddm/input/xkblayout.h
// SPDX-License-Identifier: MIT
#pragma once

#include <QObject>
#include <QStringList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

// The system keyboard layout, from systemd-localed (org.freedesktop.locale1
// on the system bus). SDDM's keyboard model lists no layouts under Wayland,
// but KWin, started by SDDM with --locale1, takes its keymap from localed,
// so this is the layout the greeter is actually typing with. Read
// asynchronously at start, then kept up to date from PropertiesChanged.
class XkbLayout : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool available READ available NOTIFY changed)
    // e.g. ["us", "de"] for X11Layout "us,de"; the first is the default
    Q_PROPERTY(QStringList layouts READ layouts NOTIFY changed)
    // one per layout, "" where it has none
    Q_PROPERTY(QStringList variants READ variants NOTIFY changed)

public:
    explicit XkbLayout(QObject *parent = nullptr);

    bool available() const { return !m_layouts.isEmpty(); }
    QStringList layouts() const { return m_layouts; }
    QStringList variants() const { return m_variants; }

Q_SIGNALS:
    void changed();

private Q_SLOTS:
    void onPropertiesChanged(const QString &interface, const QVariantMap &changed, const QStringList &invalidated);

private:
    void refresh();
    void apply(const QVariantMap &properties);

    QStringList m_layouts;
    QStringList m_variants;
};
