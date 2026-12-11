# libdrm, buildmode 2 (desktop): the hardware backends Mesa's GPU drivers
# need - intel (iris/crocus; needs libpciaccess), amdgpu (radeonsi),
# radeon (r600), nouveau. The boot manager (buildmode 1) keeps the core
# only: it renders on simpledrm/virtio with llvmpipe.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Damdgpu=enabled \
    -Dintel=enabled \
    -Dradeon=enabled \
    -Dnouveau=enabled \
    -Dvmwgfx=disabled \
    -Dtests=false

ninja -C build
ninja -C build install
