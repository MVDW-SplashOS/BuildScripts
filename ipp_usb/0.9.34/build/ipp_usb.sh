# ipp-usb - printers and scanners on USB that need no driver: this service
# makes them look like ones in the network, for CUPS and sane_airscan. udev
# starts it when such a device is there.
export GOCACHE="$PWD/.cache" GOPATH="$PWD/.go" GOFLAGS=-mod=vendor GOTOOLCHAIN=local
go build -ldflags "-s -w" -tags nethttpomithttp2 -o ipp-usb

install -v -m755 ipp-usb /usr/sbin/ipp-usb
install -v -Dm644 -t /usr/lib/udev/rules.d systemd-udev/*.rules
install -v -Dm644 -t /usr/lib/systemd/system systemd-udev/*.service
sed -i 's|/sbin/ipp-usb|/usr/sbin/ipp-usb|' /usr/lib/systemd/system/ipp-usb.service
install -v -Dm644 -t /etc/ipp-usb ipp-usb.conf
install -v -Dm644 -t /usr/share/ipp-usb/quirks ipp-usb-quirks/*
install -v -d -m755 /usr/share/man/man8
install -v -m644 ipp-usb.8 /usr/share/man/man8/
