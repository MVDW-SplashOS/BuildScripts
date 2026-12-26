# gdk-pixbuf, buildmode 2 - desktop build: PNG and JPEG (thumbnails, covers,
# wallpapers; needs jpeg built before it), and introspection for the
# GdkPixbuf-2.0 typelib. Mode 1 is the bootloader build.
meson setup build-gi \
    --prefix=/usr \
    --buildtype=release \
    -Dtests=false \
    -Dinstalled_tests=false \
    -Ddocumentation=false \
    -Dintrospection=enabled \
    -Dgio_sniffing=false \
    -Dglycin=disabled \
    -Dpng=enabled \
    -Djpeg=enabled \
    -Dtiff=disabled \
    -Dman=false

ninja -C build-gi
ninja -C build-gi install

gdk-pixbuf-query-loaders --update-cache || true
