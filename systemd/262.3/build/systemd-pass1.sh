sed -i -e 's/GROUP="render"/GROUP="video"/' \
       -e 's/GROUP="sgx", //' rules.d/50-udev-default.rules.in

# meson needs /etc/os-release to exist (LFS 8.77). Only a placeholder:
# molecule.yml has already written the real one, and overwriting it drops
# VERSION_ID and IMAGE_VERSION, which system updates (splash-update,
# mkupdate.sh) and splash-report depend on.
[ -s /etc/os-release ] || echo 'NAME="Linux From Scratch"' > /etc/os-release

mkdir -p build
cd       build

meson setup \
      --prefix=/usr                 \
      --buildtype=release           \
      -Ddefault-dnssec=no           \
      -Dfirstboot=false             \
      -Dinstall-tests=false         \
      -Dldconfig=false              \
      -Dsysusers=false              \
      -Drpmmacrosdir=no             \
      -Dhomed=disabled              \
      -Duserdb=false                \
      -Dman=disabled                \
      -Dmode=release                \
      -Dpamconfdir=no               \
      -Ddev-kvm-mode=0660           \
      -Dnobody-group=nogroup        \
      -Dsysupdate=disabled          \
      -Dukify=disabled              \
      -Ddocdir=/usr/share/doc/systemd-262.3 \
      ..
      
ninja

# An alias of systemd-udevd-varlink.socket since 262. Over the file of an older
# version meson does not make the link, it stops.
rm -fv /usr/lib/systemd/system/systemd-udevd-control.socket

# Whether this system never had its presets applied
first=no
[ -d /etc/systemd/system/multi-user.target.wants ] || first=yes

ninja install

tar -xf ../../systemd_man_pages-262.2.tar.xz \
    --no-same-owner --strip-components=1   \
    -C /usr/share/man

systemd-machine-id-setup

# Not in an update: there it would enable the units of every package that was
# built after systemd (dracut, wpa_supplicant, systemd-networkd, ...).
if [ "$first" = yes ]; then
    systemctl preset-all
fi
