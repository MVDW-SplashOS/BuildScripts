# Adwaita icon theme (GNOME default).
meson setup build \
    --prefix=/usr \
    --buildtype=release

ninja -C build

# Symlinks since 51; meson does not replace the files of an older version.
rm -fv /usr/share/icons/Adwaita/scalable/status/folder-open.svg \
    /usr/share/icons/Adwaita/cursors/move
ninja -C build install

gtk-update-icon-cache -qtf /usr/share/icons/Adwaita || true
