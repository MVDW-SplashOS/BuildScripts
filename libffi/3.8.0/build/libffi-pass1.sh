# Not "native": that is the processor of the build machine. It put AVX-512 in
# ffi_closure_alloc, and on a computer without it every Python program with a
# callback into GLib (gi) stopped with an illegal instruction.
./configure --prefix=/usr          \
            --disable-static       \
            --with-gcc-arch=x86-64

make
make install

