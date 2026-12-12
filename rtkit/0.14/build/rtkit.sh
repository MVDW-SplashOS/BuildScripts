# RealtimeKit - hands out realtime scheduling to the user's audio threads.
# PipeWire, WirePlumber and the Realtime portal ask for it on the system
# bus; without it the audio graph runs at normal priority and crackles
# under load.
#
# SplashOS builds systemd without sysusers, so the account the daemon drops
# to is created here.
getent group rtkit >/dev/null || groupadd -r rtkit
getent passwd rtkit >/dev/null || \
    useradd -r -g rtkit -d /proc -s /usr/bin/false -c "RealtimeKit" rtkit

meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dlibsystemd=enabled \
    -Dinstalled_tests=false

ninja -C build
ninja -C build install
