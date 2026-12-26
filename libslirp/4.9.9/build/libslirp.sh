# libslirp - the network of a virtual machine without root: QEMU answers for
# a small router itself, with sockets of the user.
meson setup build --prefix=/usr --buildtype=release
ninja -C build install
