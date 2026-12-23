# FFmpeg - yt-dlp (SplashOS Downloads) joins the separate video and audio
# streams of YouTube and other sites with it; it is also the general media
# tool and libraries for other programs. Shared libraries, the native
# decoders, demuxers and muxers (enough to join, cut and convert between
# containers), plus what the image has: GnuTLS for https inputs, Vorbis,
# libdrm, dav1d for AV1 (FFmpeg cannot decode that without a graphics card), and
# libvpx to write VP8 (splash-shell's screen recordings). No patent-encumbered encoders (x264/x265) and no nonfree parts.
./configure --prefix=/usr \
    --enable-shared \
    --disable-static \
    --enable-gpl \
    --enable-version3 \
    --enable-gnutls \
    --enable-libvorbis \
    --enable-libdrm \
    --enable-libdav1d \
    --enable-libvpx \
    --disable-debug \
    --disable-doc \
    --enable-pic \
    --extra-version=splashos

make
make install

ffmpeg -hide_banner -version | head -n1
