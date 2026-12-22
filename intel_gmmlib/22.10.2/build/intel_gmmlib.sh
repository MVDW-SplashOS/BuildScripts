# Intel's graphics memory library: intel_media_driver needs it. The release
# that driver names in its own notes.
cmake -S . -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_BUILD_TYPE=Release \
    -DRUN_TEST_SUITE=OFF \
    -Wno-dev

ninja -C build
ninja -C build install
