# Zig - compiler and build system, needed to build Ghostty.
# Like rust: the official pre-built toolchain (one static binary + its
# standard library sources in lib/), no compilation. zig finds lib/ next to
# its real path, so the tree stays together under /usr/lib/zig and
# /usr/bin/zig is a symlink to it.
rm -rf /usr/lib/zig
install -v -d -m755 /usr/lib/zig
cp -a zig lib LICENSE /usr/lib/zig/
ln -sfv ../lib/zig/zig /usr/bin/zig
zig version
