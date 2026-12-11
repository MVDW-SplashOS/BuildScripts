# xdg-desktop-portal-gtk - the GTK portal backend: file chooser, app
# chooser, print, notification, settings (dark style/accent for Flatpak
# apps), lockdown, ... for the SplashOS desktop (Wayfire + splash-shell).
# It replaces xdg-desktop-portal-gnome, which needs GNOME Shell/Mutter.
#
# Wallpaper portal off: it needs gnome-desktop, which SplashOS does not
# ship. Which backend serves which portal is set by
# /usr/share/xdg-desktop-portal/splashos-portals.conf (desktop-splash.yml).
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dwallpaper=disabled \
    -Dsettings=enabled \
    -Dappchooser=enabled \
    -Dlockdown=enabled

ninja -C build
ninja -C build install
