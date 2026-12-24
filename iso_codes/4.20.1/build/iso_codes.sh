# iso-codes - country/language tables (Settings, ibus).
meson setup build --prefix=/usr

ninja -C build
ninja -C build install
