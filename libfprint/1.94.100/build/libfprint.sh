# libfprint - the drivers for fingerprint readers, used by fprintd. Its hwdb
# lets readers sleep while nobody uses them, and tells Settings which work.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Ddoc=false \
    -Dgtk-examples=false \
    -Dinstalled-tests=false \
    -Dudev_hwdb=enabled \
    -Dudev_hwdb_dir=/usr/lib/udev/hwdb.d \
    -Dudev_rules=enabled \
    -Dudev_rules_dir=/usr/lib/udev/rules.d

ninja -C build
ninja -C build install

# the readers most laptops have: each needs its own library to be there
grep -q goodixmoc build/meson-info/intro-targets.json
