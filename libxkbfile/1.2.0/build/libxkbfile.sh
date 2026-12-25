# X11 client library for Xwayland/Mutter/GTK3 (BLFS Xorg libraries).
# Only meson since 1.2.0.
meson setup build \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --buildtype=release \
    -Ddefault_library=shared

ninja -C build
ninja -C build install
