# spice-protocol - the headers of SPICE, the remote screen of virtual
# machines. Only to build spice_vdagent.
meson setup build --prefix=/usr --buildtype=release
ninja -C build install
