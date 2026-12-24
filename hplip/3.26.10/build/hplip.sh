# HPLIP (hpcups only) - HP's printer driver: the hpcups filter and its
# CUPS .drv file. The Python tools (hp-setup, hp-toolbox), the `hp`
# backend, scanning and fax are not built; CUPS's own usb/ipp/socket
# backends drive the printers. No Python/Qt/SANE/net-snmp needed.
# Without libImageProcessor: HP ships that as a binary only, make install does
# not install it here, and hpcups does not start when it is linked to it. The
# option leaves out the calls, the Makefile links it all the same.
sed -i 's/ -lImageProcessor / /' Makefile.in

# Where its settings are is only set for a full build: hpcups looked for
# /hplip.conf, and with it for HP's plug-in (the driver manager installs that).
sed -i 's|-DCONFDIR=\\"$(hplip_confdir)\\"|-DCONFDIR=\\"/etc/hp\\"|' Makefile.in
grep -q 'DCONFDIR=\\"/etc/hp' Makefile.in

# configure saves SAVE_CPPFLAGS but restores CFLAGS="$save_CFLAGS", which
# is never set, so whatever CFLAGS we pass is wiped. Save it properly.
sed -i 's/^SAVE_CPPFLAGS="\$CPPFLAGS"$/&; save_CFLAGS="$CFLAGS"/' configure
grep -q '; save_CFLAGS="\$CFLAGS"$' configure

# gnu17: GCC 16 defaults to C23 (K&R-style () declarations, bool).
# -fpermissive: prnt/hpps/pserror.c has `static column = 0;` (implicit
# int), an error since GCC 14 in every C mode.
CFLAGS="${CFLAGS:--O2 -g} -std=gnu17 -fpermissive" \
./configure --prefix=/usr \
    --sysconfdir=/etc \
    --disable-static \
    --enable-hpcups-only-build \
    --enable-hpcups-install \
    --enable-cups-drv-install \
    --disable-cups-ppd-install \
    --disable-hpijs-install \
    --disable-network-build \
    --disable-scan-build \
    --disable-gui-build \
    --disable-fax-build \
    --disable-dbus-build \
    --disable-pp-build \
    --disable-doc-build \
    --disable-imageProcessor-build \
    --disable-qt5 \
    --disable-qt4 \
    --disable-policykit \
    --disable-foomatic-drv-install \
    --disable-foomatic-rip-hplip-install \
    --disable-apparmor_build

make
make install

# a filter that misses a library only fails when somebody prints
if ldd /usr/lib/cups/filter/hpcups | grep "not found"; then false; fi
grep -q /etc/hp/hplip.conf /usr/lib/cups/filter/hpcups
