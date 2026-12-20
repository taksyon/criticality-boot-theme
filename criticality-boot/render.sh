#!/usr/bin/env sh
# criticality-boot/render.sh
# Re-render every PNG from the QML scenes, sync the SDDM theme's copies,
# then rebuild the GRUB themes.
#
#   ./render.sh            # everything
#   ./render.sh core       # only jobs whose name starts with "core" (skips GRUB rebuild)
#
# Needs Qt 6's `qml` tool (qt6.qtdeclarative); the GRUB step also needs
# python3 and grub-mkfont (grub2). Fonts are loaded from qml/fonts, so
# nothing has to be installed system-wide. Runs headless.
set -eu
cd "$(dirname "$0")"
export QT_QPA_PLATFORM=offscreen
export QT_QUICK_BACKEND=software

if [ $# -gt 0 ]; then
  qml qml/Render.qml -- "$1"
  exit 0
fi

qml qml/Render.qml

# SDDM runs live QML but plays the same core frames and digits as Plymouth
img=theme/criticality/images
cp $img/core-*.png $img/ring-outer.png $img/ring-hazard.png $img/glow-teal.png \
   $img/keff.png $img/digit-c-*.png $img/bullet.png sddm/criticality/assets/

for bg in grub/backgrounds/*.png; do
  python3 grub/make-theme.py "$(basename "$bg" .png)"
done
