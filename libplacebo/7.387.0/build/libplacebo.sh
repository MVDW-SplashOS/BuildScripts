# libplacebo - colour and HDR handling, for mpv, which does not build without
# it. Only that part: SplashOS Media draws with mpv's own OpenGL
# renderer, so libplacebo's Vulkan and OpenGL ones (which need submodules
# the tarball does not have) stay out.

# Without Vulkan it still compiles vulkan/stubs.c (functions that only say
# there is no Vulkan), which needs the Vulkan headers: leave that file out.
sed -i "/sources += 'vulkan\/stubs.c'/d" src/vulkan/meson.build

meson setup build \
    --prefix=/usr \
    --libdir=/usr/lib \
    --buildtype=release \
    -Dvulkan=disabled \
    -Dopengl=disabled \
    -Dglslang=disabled \
    -Dshaderc=disabled \
    -Dlibdovi=disabled \
    -Dunwind=disabled \
    -Ddemos=false \
    -Dtests=false

ninja -C build
ninja -C build install
