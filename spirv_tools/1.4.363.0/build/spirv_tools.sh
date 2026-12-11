# SPIRV-Tools - SPIR-V optimizer/validator; Mesa links it when it builds
# its CLC compilers (intel-clc for the Intel drivers).
cmake -S . -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_BUILD_TYPE=Release \
    -DSPIRV_WERROR=OFF \
    -DBUILD_SHARED_LIBS=ON \
    -DSPIRV_TOOLS_BUILD_STATIC=OFF \
    -DSPIRV-Headers_SOURCE_DIR=/usr \
    -DSPIRV_SKIP_TESTS=ON
ninja -C build
ninja -C build install
