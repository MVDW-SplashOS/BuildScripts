# squashfs-tools - mksquashfs/unsquashfs. Used by splash-appimage to
# inspect and repack AppImages without mounting them.
#
# In the archive the actual sources
# (with the Makefile) live in its squashfs-tools/ subdirectory.
cd squashfs-tools

# Match the compressors AppImages actually use: gzip (the classic
# AppImage type-2 default), xz, lz4 and zstd. LZO is not packaged, so it
# stays disabled. zlib/xz/lz4/zstd were built earlier in the base chain.
make \
    GZIP_SUPPORT=1 \
    XZ_SUPPORT=1 \
    LZ4_SUPPORT=1 \
    ZSTD_SUPPORT=1 \
    LZO_SUPPORT=0

# Install by hand instead of `make install`: that also makes the manual pages,
# and since 4.7 those need help2man, which the image does not have.
install -v -d -m755 /usr/bin
install -v -m755 mksquashfs unsquashfs /usr/bin
ln -sfv unsquashfs /usr/bin/sqfscat
ln -sfv mksquashfs /usr/bin/sqfstar
