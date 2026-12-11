# SplashAdwaita - the SplashOS libadwaita: upstream libadwaita 1.6.2 with
# the SplashOS desktop components in its stylesheet (panel, quick settings,
# OSD, dash, app grid, pill entries) and two extra widgets
# (AdwFeatureToggle, AdwWorkspaceIndicator). Installs as libadwaita-1, a
# drop-in replacement: same soname and API, apps need no rebuild.
# Replaces upstream libadwaita 1.6.2 in the desktop edition (the bootloader
# edition keeps upstream 1.5.6). The stylesheet is compiled from SCSS here,
# so sassc must be built first (desktop-gnome builds it).
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dtests=false \
    -Dexamples=false \
    -Dintrospection=enabled \
    -Dvapi=false \
    -Dgtk_doc=false \
    --wrap-mode=nodownload

ninja -C build
ninja -C build install
