# Zig 0.17 - builds the SplashOS Terminal's libghostty. Beside the zig package
# (0.15, which Ghostty needs): every Zig release changes the language, so a
# program builds with one series only. The command is zig-0.17.
# Like zig: the official pre-built toolchain, no compilation. It finds lib/
# next to its real path, so the tree stays together.
rm -rf /usr/lib/zig-0.17
install -v -d -m755 /usr/lib/zig-0.17
cp -a zig lib LICENSE /usr/lib/zig-0.17/
ln -sfv ../lib/zig-0.17/zig /usr/bin/zig-0.17
zig-0.17 version
