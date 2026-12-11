# gtk4-layer-shell - lets GTK4 apps be wlr-layer-shell surfaces (panels,
# overlays, backgrounds). The SplashOS shell (splash-shell) is built on it.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dexamples=false \
    -Ddocs=false \
    -Dtests=false \
    -Dintrospection=false \
    -Dvapi=false

ninja -C build
ninja -C build install
