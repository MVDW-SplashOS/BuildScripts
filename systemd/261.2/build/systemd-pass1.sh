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
      -Ddocdir=/usr/share/doc/systemd-261.2 \
      ..
      
ninja
ninja install

tar -xf ../../systemd_man_pages-261.2.tar.xz \
    --no-same-owner --strip-components=1   \
    -C /usr/share/man

systemd-machine-id-setup

systemctl preset-all
