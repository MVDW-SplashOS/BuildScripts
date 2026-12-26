# glslang - makes SPIR-V of shaders. Only to build the Vulkan drivers of Mesa.
cmake -S . -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_BUILD_TYPE=Release \
    -DENABLE_OPT=OFF \
    -DGLSLANG_TESTS=OFF
ninja -C build
ninja -C build install
