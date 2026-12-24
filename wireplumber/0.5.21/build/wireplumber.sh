# WirePlumber - PipeWire session/policy manager.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dsystem-lua=true \
    -Dintrospection=disabled \
    -Ddoc=disabled \
    -Dtests=false \
    -Ddbus-tests=false \
    -Dsystemd-user-service=true \
    -Delogind=disabled

ninja -C build
ninja -C build install

# PipeWire is built without libcamera (V4L2 covers USB webcams): do not look
# for it at every login.
install -v -d /usr/share/wireplumber/wireplumber.conf.d
cat > /usr/share/wireplumber/wireplumber.conf.d/50-splashos.conf << "CONF"
wireplumber.profiles = {
  main = {
    monitor.libcamera = disabled
  }
}
CONF
