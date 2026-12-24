# sane-airscan - scanners that need no driver (eSCL "AirScan" and WSD): most
# scanners in a network, and those on USB through ipp_usb.
meson setup build \
    --prefix=/usr \
    --sysconfdir=/etc \
    --buildtype=release

ninja -C build
ninja -C build install
