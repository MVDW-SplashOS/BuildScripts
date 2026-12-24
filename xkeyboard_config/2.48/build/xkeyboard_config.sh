# xkeyboard-config - keymap data for libxkbcommon (meson, no C deps)
meson setup build \
    --prefix=/usr \
    --buildtype=release

ninja -C build

# The data lives in xkeyboard-config-2 now, with links in the old places:
# files of an older version there (a rebuild on a running system) are in the way.
rm -rf /usr/share/X11/xkb /usr/share/pkgconfig/xkeyboard-config.pc \
       /usr/share/man/man7/xkeyboard-config.7
ninja -C build install
