# libvpx - the VP8 and VP9 encoder. FFmpeg has none of its own;
# splash-shell's screen recordings are VP8 in WebM, as GNOME's.
# Needs nasm for the SIMD code.
./configure --prefix=/usr \
    --enable-shared \
    --disable-static \
    --enable-pic \
    --enable-vp9-highbitdepth \
    --disable-examples \
    --disable-tools \
    --disable-docs \
    --disable-unit-tests \
    --disable-install-bins

make
make install
