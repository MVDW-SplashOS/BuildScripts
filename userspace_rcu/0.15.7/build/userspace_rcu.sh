# userspace-rcu (liburcu) - RCU for userspace; bcachefs-tools runs the
# kernel's bcachefs code in userspace on top of it.
./configure --prefix=/usr                              \
            --disable-static                           \
            --docdir=/usr/share/doc/userspace-rcu-0.15.7

make
make install
