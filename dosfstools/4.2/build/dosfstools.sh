# dosfstools - mkfs.fat / fsck.fat. The SplashOS installer formats the EFI
# System Partition with it. --enable-compat-symlinks adds the classic
# mkfs.vfat / mkdosfs / fsck.vfat names.
./configure --prefix=/usr                    \
            --enable-compat-symlinks         \
            --mandir=/usr/share/man          \
            --docdir=/usr/share/doc/dosfstools-4.2

make
make install
