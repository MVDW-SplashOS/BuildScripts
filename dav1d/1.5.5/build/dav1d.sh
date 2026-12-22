# dav1d - the AV1 decoder. FFmpeg's own AV1 decoder only works on a
# graphics card that can do it, and YouTube and Netflix-like sites send AV1.
# Needs nasm for the SIMD code (without it, it is several times slower).
meson setup build \
    --prefix=/usr \
    --libdir=/usr/lib \
    --buildtype=release \
    -Denable_tests=false

ninja -C build
ninja -C build install
