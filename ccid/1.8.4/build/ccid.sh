# ccid - the driver for USB smart card readers and security keys with a card
# in them, used by pcscd (pcsc_lite). Its udev rules hand the readers to pcscd.
meson setup build \
    --prefix=/usr \
    --buildtype=release

ninja -C build
ninja -C build install
