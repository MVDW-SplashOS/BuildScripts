# NASM - the assembler of FFmpeg's hand-written SIMD code (without it
# FFmpeg builds with plain C only: several times slower at decoding).
./configure --prefix=/usr

make
make install
