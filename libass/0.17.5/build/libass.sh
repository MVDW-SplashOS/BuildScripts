# libass - draws subtitles (ASS/SSA and plain text), for mpv. Needs freetype,
# fribidi, harfbuzz, fontconfig, and nasm for the SIMD code.
./configure --prefix=/usr \
    --disable-static

make
make install
