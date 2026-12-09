# btrfs-progs - mkfs.btrfs, btrfs, fsck.btrfs. The SplashOS installer can
# format root, logs and data as btrfs (the kernel has BTRFS_FS=y).
# --disable-convert: no ext2/reiserfs converter (would pull in their libs);
# --disable-documentation: needs sphinx; --disable-python: no libbtrfsutil
# bindings needed.
./configure --prefix=/usr              \
            --disable-documentation    \
            --disable-convert          \
            --disable-python

make
make install
