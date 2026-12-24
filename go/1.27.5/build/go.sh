# Go - builds ipp_usb. Like rust and zig: the official pre-built toolchain,
# no compilation. Without its tests, which are half of it.
rm -rf /usr/lib/go
rm -rf test api doc misc
find src -name testdata -prune -exec rm -rf {} +
find src -name '*_test.go' -delete
install -v -d -m755 /usr/lib/go
cp -a bin lib pkg src VERSION go.env LICENSE /usr/lib/go/
ln -sfv ../lib/go/bin/go /usr/bin/go
ln -sfv ../lib/go/bin/gofmt /usr/bin/gofmt
go version
