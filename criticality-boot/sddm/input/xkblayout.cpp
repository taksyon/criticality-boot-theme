// criticality-boot/sddm/input/xkblayout.cpp
// SPDX-License-Identifier: MIT
#include "xkblayout.h"

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDBusVariant>

namespace {
const QString Service = QStringLiteral("org.freedesktop.locale1");
const QString Path = QStringLiteral("/org/freedesktop/locale1");
const QString Interface = QStringLiteral("org.freedesktop.locale1");
const QString PropertiesInterface = QStringLiteral("org.freedesktop.DBus.Properties");

// "us,de" -> ["us", "de"]; keeps empty entries so variants line up with layouts
QStringList splitList(const QString &value)
{
    return value.isEmpty() ? QStringList{} : value.split(QLatin1Char(','));
}
} // namespace

XkbLayout::XkbLayout(QObject *parent)
    : QObject(parent)
{
    QDBusConnection::systemBus().connect(Service, Path, PropertiesInterface, QStringLiteral("PropertiesChanged"), this,
                                         SLOT(onPropertiesChanged(QString, QVariantMap, QStringList)));
    refresh();
}

void XkbLayout::refresh()
{
    auto call = QDBusMessage::createMethodCall(Service, Path, PropertiesInterface, QStringLiteral("GetAll"));
    call << Interface;
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(call), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher *w) {
        QDBusPendingReply<QVariantMap> reply = *w;
        if (!reply.isError())
            apply(reply.value());
        w->deleteLater();
    });
}

void XkbLayout::onPropertiesChanged(const QString &interface, const QVariantMap &changed, const QStringList &invalidated)
{
    if (interface != Interface)
        return;
    const QString layout = QStringLiteral("X11Layout"), variant = QStringLiteral("X11Variant");
    if (invalidated.contains(layout) || invalidated.contains(variant))
        refresh();
    else if (changed.contains(layout) || changed.contains(variant))
        apply(changed);
}

void XkbLayout::apply(const QVariantMap &properties)
{
    auto value = [&](const QString &key, const QStringList &current) {
        if (!properties.contains(key))
            return current;
        QVariant v = properties.value(key);
        if (v.canConvert<QDBusVariant>())
            v = v.value<QDBusVariant>().variant();
        return splitList(v.toString());
    };
    const QStringList layouts = value(QStringLiteral("X11Layout"), m_layouts);
    QStringList variants = value(QStringLiteral("X11Variant"), m_variants);
    while (variants.size() < layouts.size())
        variants << QString();
    if (layouts == m_layouts && variants == m_variants)
        return;
    m_layouts = layouts;
    m_variants = variants;
    Q_EMIT changed();
}
