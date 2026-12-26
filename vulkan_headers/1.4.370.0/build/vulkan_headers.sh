# Vulkan-Headers - for the loader, Mesa and virglrenderer.
cmake -S . -B build -G Ninja -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release
ninja -C build install
