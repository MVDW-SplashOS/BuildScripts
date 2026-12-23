# curl, buildmode 2 - desktop build. Same minimal feature set as mode 1,
# plus HTTP/2, and pointed at the system trust store make-ca generates. Without an
# explicit CA path libcurl verifies nothing successfully, and flatpak/
# ostree (libcurl backend) could not talk to Flathub over HTTPS.
# HTTP/2 (nghttp2, built before this) is needed by ostree: the Store's app
# list is thousands of small files, and over HTTP/1.1 fetching them opens
# thousands of connections, which time out on many networks.
./configure --prefix=/usr \
    --with-openssl \
    --with-ca-bundle=/etc/pki/tls/certs/ca-bundle.crt \
    --with-ca-path=/etc/ssl/certs \
    --without-libpsl \
    --without-brotli \
    --without-zstd \
    --without-libidn2 \
    --with-nghttp2 \
    --without-librtmp \
    --without-libssh2 \
    --without-libgsasl \
    --disable-ldaps \
    --disable-manual

make
make install
