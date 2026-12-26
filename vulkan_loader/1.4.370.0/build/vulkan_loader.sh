# Vulkan-Loader - libvulkan.so, which finds the drivers (Mesa's) for programs.
cmake -S . -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_INSTALL_SYSCONFDIR=/etc \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_TESTS=OFF
ninja -C build
ninja -C build install
