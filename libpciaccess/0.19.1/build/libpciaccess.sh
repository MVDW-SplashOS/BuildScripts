# libpciaccess - PCI device access; libdrm's Intel backend needs it
# (buildmode 2 of libdrm, desktop GPU drivers).
meson setup build --prefix=/usr --buildtype=release
ninja -C build
ninja -C build install
