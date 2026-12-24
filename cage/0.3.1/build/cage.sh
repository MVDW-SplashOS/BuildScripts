# cage - meson build (kiosk Wayland compositor: shows splash-boot-manager, and
# the login screen on the desktop). Needs wlroots 0.20. scdoc is absent in the
# chroot; man-pages is a feature-auto option so the man pages are skipped.
# werror is a project default - disable it.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dwerror=false

ninja -C build
ninja -C build install
