# fprintd - the service for fingerprint readers: it keeps the fingers (in
# /var/lib/fprint, on the data partition) and compares them. Settings >
# Accounts adds fingers; the login screen uses pam_fprintd (see greetd).
# It starts when a program asks for it.
meson setup build \
    --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --libexecdir=/usr/lib \
    --buildtype=release \
    -Dman=false \
    -Dgtk_doc=false \
    -Dpam_modules_dir=/usr/lib/security \
    -Dsystemd_system_unit_dir=/usr/lib/systemd/system \
    -Ddbus_service_dir=/usr/share/dbus-1/system-services

ninja -C build
ninja -C build install
