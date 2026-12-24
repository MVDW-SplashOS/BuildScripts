# SANE - the drivers for scanners. Its udev rules let the person at the
# computer use a scanner, also from an app in a sandbox such as Document
# Scanner, which brings the drivers itself.
getent group scanner >/dev/null || groupadd -r scanner

./configure --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --disable-static \
    --disable-locking \
    --without-snmp \
    --without-gphoto2 \
    --without-v4l

make
make install

# Scanners that need no driver of their maker are for sane_airscan; with this
# one they would be in the list twice.
sed -i 's/^escl$/#escl/' /etc/sane.d/dll.conf

# found by their USB numbers; systemd's 70-uaccess.rules gives access to them
install -v -m644 tools/udev/libsane.rules /usr/lib/udev/rules.d/65-libsane.rules
