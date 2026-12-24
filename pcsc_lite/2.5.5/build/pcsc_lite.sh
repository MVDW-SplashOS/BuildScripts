# pcsc-lite - pcscd, the service for smart card readers. The kernel has no
# driver for them: pcscd talks to the reader itself, with the driver of the
# ccid package. It starts when a program asks for a card.
#
# SplashOS builds systemd without sysusers, so the account the service runs
# as is created here.
getent group pcscd >/dev/null || groupadd -r pcscd
getent passwd pcscd >/dev/null || \
    useradd -r -g pcscd -d / -s /usr/bin/false -c "PC/SC Smart Card Daemon" pcscd

meson setup build \
    --prefix=/usr \
    --sysconfdir=/etc \
    --buildtype=release \
    -Dlibudev=true \
    -Dlibsystemd=true \
    -Dsystemdunit=system \
    -Dpolkit=true

ninja -C build
ninja -C build install

systemctl enable pcscd.socket || true
