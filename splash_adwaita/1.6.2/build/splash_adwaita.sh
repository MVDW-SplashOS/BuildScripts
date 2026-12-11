# SplashAdwaita - the SplashOS libadwaita: upstream libadwaita 1.6.2 with
# the SplashOS desktop components in its stylesheet (panel, quick settings,
# OSD, dash, app grid, pill entries) and two extra widgets
# (AdwFeatureToggle, AdwWorkspaceIndicator). Installs as libadwaita-1, a
# drop-in replacement: same soname and API, apps need no rebuild.
# Replaces upstream libadwaita 1.6.2 in the desktop edition (the bootloader
# edition keeps upstream 1.5.6). The stylesheet is compiled from SCSS here,
# so sassc must be built first (desktop-splash builds it).
#
# The source carries libadwaita's git-checkout wraps (gtk, appstream,
# gi-docgen, sassc and libsass.wrap, a wrap-redirect into
# sassc/subprojects/). Meson >= 1.12 resolves every wrap at setup, and the
# redirect target only exists after a git download, so setup fails with
# "wrap-redirect filename ... does not exist" even with nodownload. Every
# dependency is a system package here: drop the wraps.
rm -f subprojects/*.wrap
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
