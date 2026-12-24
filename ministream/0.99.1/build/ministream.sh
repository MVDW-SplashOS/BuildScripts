# Reads AppStream metadata; libadwaita 1.10 uses it for the release notes in
# the About window, in place of the much larger appstream library.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dtests=false \
    -Dintrospection=disabled \
    -Das-compare=disabled \
    --wrap-mode=nodownload

ninja -C build
ninja -C build install
