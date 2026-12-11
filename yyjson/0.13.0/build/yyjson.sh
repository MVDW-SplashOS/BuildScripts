# yyjson - JSON library (CMake). Wayfire's wf-json needs it; without a
# system copy its meson wrap would git-clone it, which the offline chroot
# cannot do.
cmake -B build \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=ON \
    -DYYJSON_BUILD_TESTS=OFF \
    -DYYJSON_BUILD_DOC=OFF
cmake --build build
cmake --install build
