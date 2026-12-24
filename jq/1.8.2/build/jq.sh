# jq - reads and changes JSON on the command line. bcachefs-tools
# needs it to build from version 1.40. Oniguruma (regular expressions) is
# the copy that comes with the release, linked in.
./configure --prefix=/usr \
    --disable-static \
    --disable-docs \
    --with-oniguruma=builtin

make
make install
