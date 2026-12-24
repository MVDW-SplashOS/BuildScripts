# libglvnd - libGL, libEGL and libGLESv2 that hand every call to the driver of
# the graphics card at hand. That is Mesa (built with -Dglvnd=enabled), and
# next to it NVIDIA's own driver when it is installed in Settings: computers
# with both Intel or AMD and NVIDIA graphics need the two at the same time.
# Before mesa, which only installs its half (libEGL_mesa, libGLX_mesa).
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dx11=enabled \
    -Dglx=enabled \
    -Dgles1=false \
    -Dasm=enabled

ninja -C build
ninja -C build install
