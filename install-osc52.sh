#!/bin/bash
set -e

BUILD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JOBS=$(nproc)

echo "=============================================="
echo "  OSC 52 Support for xfce4-terminal on Arch"
echo "=============================================="
echo "  Using $JOBS parallel jobs"
echo "=============================================="
echo ""

###############################################################################
# 1. Install dependencies
###############################################################################
echo ">>> Step 1: Installing build dependencies..."
sudo pacman -S --needed --noconfirm \
    base-devel meson vala gobject-introspection \
    xfconf libxfce4ui libxfce4util garcon exo libnotify libepoxy startup-notification \
    gtk3 pango glib2 fribidi pcre2 icu gnutls lz4

###############################################################################
# 2. Build VTE with OSC 52
###############################################################################
echo ""
echo ">>> Step 2: Building VTE with OSC 52 (parallel: $JOBS jobs)..."
cd "$BUILD_DIR/vte"

git checkout 0.84.0
git checkout -- .
git apply "$BUILD_DIR/vte-osc52.patch"
echo "  [patched] VTE"

rm -rf build
meson setup build \
    --prefix=/usr \
    --libdir=/usr/lib \
    --buildtype=release \
    -Dgtk3=true \
    -Dgtk4=false

ninja -C build -j$JOBS
sudo ninja -C build install
sudo ldconfig
echo "  [done] VTE installed"

###############################################################################
# 3. Build xfce4-terminal with OSC 52
###############################################################################
echo ""
echo ">>> Step 3: Building xfce4-terminal with OSC 52 (parallel: $JOBS jobs)..."
cd "$BUILD_DIR/xfce4-terminal"

git checkout master
git checkout -- .
git apply "$BUILD_DIR/xfce4-terminal-osc52.patch"
echo "  [patched] xfce4-terminal"

rm -rf build
meson setup build \
    --prefix=/usr \
    --libdir=/usr/lib \
    --buildtype=release

ninja -C build -j$JOBS
sudo ninja -C build install
echo "  [done] xfce4-terminal installed"

###############################################################################
# 4. Prevent pacman overwrites
###############################################################################
echo ""
echo ">>> Step 4: Configuring pacman ignore..."

if ! grep -q "IgnorePkg.*vte3" /etc/pacman.conf 2>/dev/null; then
    echo "" | sudo tee -a /etc/pacman.conf > /dev/null
    echo "# Ignore patched OSC 52 packages" | sudo tee -a /etc/pacman.conf > /dev/null
    echo "IgnorePkg = vte3 xfce4-terminal" | sudo tee -a /etc/pacman.conf > /dev/null
    echo "  [done] Added to /etc/pacman.conf"
else
    echo "  [skip] Already configured"
fi

###############################################################################
# Done
###############################################################################
echo ""
echo "=============================================="
echo "  DONE!"
echo "=============================================="
echo ""
echo "Enable OSC 52:"
echo "  xfce4-terminal -> Edit -> Preferences -> General -> Clipboard"
echo "  Check 'Allow clipboard write access (OSC 52)'"
echo ""
echo "Test:"
echo "  printf '\\033]52;c;%s\\033\\\\' \"\$(echo -n 'OSC52 works!' | base64)\""
echo ""
