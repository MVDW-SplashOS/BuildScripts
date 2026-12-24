./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/xz-5.8.5
            
make
make check
make install
