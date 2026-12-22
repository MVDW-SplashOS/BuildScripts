# libva - VA-API: programs hand video to the GPU to decode (Surf's Chromium,
# FFmpeg). Each GPU's driver is a module in /usr/lib/dri: Mesa's for AMD,
# NVIDIA (nouveau) and virtio, intel_media_driver's for Intel. Before mesa,
# which builds its drivers against it.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dwith_x11=yes \
    -Dwith_glx=no \
    -Dwith_wayland=yes

ninja -C build
ninja -C build install
