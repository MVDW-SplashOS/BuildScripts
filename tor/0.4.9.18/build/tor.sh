# Tor, for SplashBrowser's Tor windows: the browser runs its own tor
# (its own data directory and ports, ended with the browser), so nothing
# is enabled here and no system service runs. Needs libevent, openssl and
# zlib; uses xz (lzma), zstd and libcap when there. No asciidoc: no man
# pages.
./configure --prefix=/usr \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --disable-asciidoc

make
make install
test -x /usr/bin/tor
