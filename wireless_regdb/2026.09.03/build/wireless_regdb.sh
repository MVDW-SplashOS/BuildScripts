# wireless-regdb - which Wi-Fi channels and power levels each country
# allows. Without it the kernel stays on its built-in "world" rules, which
# block most 5 and 6 GHz channels.
#
# The files are prebuilt and signed; the kernel (CFG80211_REQUIRE_SIGNED_
# REGDB) checks regulatory.db.p7s against its compiled-in keys, so they are
# installed as they are.
install -v -d /usr/lib/firmware /usr/share/man/man5
install -v -m644 regulatory.db regulatory.db.p7s /usr/lib/firmware/
install -v -m644 regulatory.db.5 /usr/share/man/man5/

# cfg80211 is built in and looks for the database once, while the initramfs
# is still the root: it has to be in there. bcachefs_tools regenerates the
# image's initramfs later in the build.
install -v -d /etc/dracut.conf.d
cat > /etc/dracut.conf.d/50-splashos-regdb.conf << "CONF"
install_items+=" /usr/lib/firmware/regulatory.db /usr/lib/firmware/regulatory.db.p7s "
CONF
