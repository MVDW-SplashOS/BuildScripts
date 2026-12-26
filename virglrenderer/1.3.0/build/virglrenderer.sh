# virglrenderer - OpenGL of a virtual machine on the graphics card of this
# computer, for QEMU.
meson setup build --prefix=/usr --buildtype=release -Dtests=false
ninja -C build install
