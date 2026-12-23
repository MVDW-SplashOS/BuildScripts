# mpv - only the library: libmpv plays the files of SplashOS Media.
# Needs ffmpeg, libass, libplacebo, mesa (OpenGL/EGL), libva (decoding on the
# GPU) and pipewire. No scripts: mpv wants Lua 5.1/5.2, the image has 5.4.

# mpv frees the colour representation surface (wayland-protocols 1.44) behind a
# check for 1.41, the version here: give those lines the check they need.
sed -i '/^void vo_wayland_handle_color(/,/^}/ {
    /^        if (wl->color_representation_surface) {$/,/^        }$/ {
        s/^        if (wl->color_representation_surface) {$/#if HAVE_WAYLAND_PROTOCOLS_1_44\n&/
        s/^        }$/&\n#endif/
    }
}' video/out/wayland_common.c

meson setup build \
    --prefix=/usr \
    --libdir=/usr/lib \
    --buildtype=release \
    -Dlibmpv=true \
    -Dcplayer=false \
    -Dlua=disabled \
    -Djavascript=disabled \
    -Dvulkan=disabled \
    -Dmanpage-build=disabled \
    -Dgl=enabled \
    -Degl=enabled \
    -Dplain-gl=enabled \
    -Dpipewire=enabled \
    -Dvaapi=enabled

ninja -C build
ninja -C build install
