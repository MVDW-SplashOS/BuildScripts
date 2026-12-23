# LVM2 - only the device-mapper library and dmsetup are built: cryptsetup
# needs libdevmapper. The LVM tools themselves (and libaio, which only
# they need) are not part of the desktop yet.
./configure --prefix=/usr \
    --enable-pkgconfig \
    --enable-udev_sync \
    --enable-udev_rules \
    --with-thin=none \
    --with-cache=none

# One job: in parallel two makes compile dmsetup at the same time and the link
# can read a half-written object (undefined reference to main).
make -j1 device-mapper
make -j1 install_device-mapper
