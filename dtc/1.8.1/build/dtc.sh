# dtc - libfdt, which QEMU cannot be built without: it would fetch it with git
# in the middle of the build.
meson setup build --prefix=/usr --buildtype=release -Dtests=false -Dpython=disabled -Dyaml=disabled -Dvalgrind=disabled
ninja -C build install
