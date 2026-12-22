# mpv - only the library: libmpv plays the files of SplashOS Media Player.
# Needs ffmpeg, libass, libplacebo, mesa (OpenGL/EGL), libva (decoding on the
# GPU) and pipewire. No scripts: mpv wants Lua 5.1/5.2, the image has 5.4.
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
