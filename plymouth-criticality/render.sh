#!/usr/bin/env sh
# Re-render every PNG in theme/criticality/images from the QML scenes.
#
#   ./render.sh            # everything
#   ./render.sh core       # only jobs whose name starts with "core"
#
# Needs Qt 6's `qml` tool (qt6.qtdeclarative). Fonts are loaded from qml/fonts,
# so nothing has to be installed system-wide. Runs headless.
set -eu
cd "$(dirname "$0")"
export QT_QPA_PLATFORM=offscreen
export QT_QUICK_BACKEND=software
if [ $# -gt 0 ]; then
  exec qml qml/Render.qml -- "$1"
else
  exec qml qml/Render.qml
fi
