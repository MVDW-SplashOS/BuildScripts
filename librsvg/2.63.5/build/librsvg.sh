# librsvg - draws SVG for everything that is not GTK 4 (which draws SVG by
# itself since 4.22): the gdk-pixbuf loader that GTK 3 needs for the symbolic
# icons, thumbnails, the Rsvg-2.0 typelib and rsvg-convert.
#
# Meson and cargo-c (package cargo_c) since 2.59. The upstream tarball does NOT
# vendor its crates: SourceStream does it at repack time (`cargo_vendor: true`
# in upstream-sources.yml -> cargo vendor --locked + a .cargo/config.toml
# redirecting crates-io to vendor/), so the chroot build runs offline (same
# scheme as splash_boot_manager).
export CARGO_HOME="$PWD/.cargo-home"
export CARGO_NET_OFFLINE=true

meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dintrospection=enabled \
    -Dpixbuf=enabled \
    -Dpixbuf-loader=enabled \
    -Drsvg-convert=enabled \
    -Davif=disabled \
    -Dvala=disabled \
    -Ddocs=disabled \
    -Dtests=false

ninja -C build
ninja -C build install

# Register the new SVG loader in the read-only image's loader cache
gdk-pixbuf-query-loaders --update-cache || true
