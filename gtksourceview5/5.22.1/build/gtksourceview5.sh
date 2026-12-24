# GtkSourceView 5 - the source code editing widget (syntax highlighting,
# line numbers, search, style schemes) for GTK 4. Used by the SplashOS Text
# Editor.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dbuild-testsuite=false \
    -Dintrospection=enabled \
    -Dvapi=false \
    -Ddocumentation=false \
    -Dsysprof=false

ninja -C build
ninja -C build install
