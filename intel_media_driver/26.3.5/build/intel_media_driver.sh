# Intel's VA-API driver (iHD_drv_video.so): video decoding on Intel GPUs from
# Broadwell (2014) on; Mesa has none for them. Without the shaders that come
# as binaries only (ENABLE_NONFREE_KERNELS): decoding does not need them.
cmake -S . -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_BUILD_TYPE=Release \
    -DLIBVA_DRIVERS_PATH=/usr/lib/dri \
    -DENABLE_NONFREE_KERNELS=OFF \
    -DBUILD_CMRTLIB=OFF \
    -Wno-dev

ninja -C build
ninja -C build install
test -f /usr/lib/dri/iHD_drv_video.so
