# Intel's VA-API driver (iHD_drv_video.so): video decoding on Intel GPUs from
# Broadwell (2014) on; Mesa has none for them. Without the shaders that come
# as binaries only (ENABLE_NONFREE_KERNELS): decoding does not need them.
# Warnings are not fatal: GCC 16 reports a false array-bounds inside libstdc++
# (media_ddi_encode_hevc.cpp) and the driver builds with -Werror by default.
cmake -S . -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_BUILD_TYPE=Release \
    -DLIBVA_DRIVERS_PATH=/usr/lib/dri \
    -DENABLE_NONFREE_KERNELS=OFF \
    -DBUILD_CMRTLIB=OFF \
    -DMEDIA_BUILD_FATAL_WARNINGS=OFF \
    -Wno-dev

ninja -C build
ninja -C build install
test -f /usr/lib/dri/iHD_drv_video.so
# It always compiles with -g: 551 MB with the debug info, 23 MB without.
strip --strip-unneeded /usr/lib/dri/iHD_drv_video.so
