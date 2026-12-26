# QEMU - virtual machines, for Virtuals. Only PCs (x86_64), with KVM. Virtuals
# draws the screen itself, through the D-Bus display, so QEMU gets no window. VNC:
# for a machine that is to be reached from another computer. spice_protocol: copying text to and from a
# machine; only headers, nothing of SPICE is in it.
#
# Everything it may use is named: configure fails when something is missing,
# instead of leaving it out without a word. The firmware (SeaBIOS, UEFI) comes
# ready-made with QEMU.
./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --libdir=lib \
    --target-list=x86_64-softmmu \
    --enable-kvm --enable-tools --enable-modules \
    --enable-dbus-display --enable-opengl --enable-virglrenderer --enable-spice-protocol \
    --enable-slirp --enable-libusb --enable-tpm --enable-virtfs --enable-seccomp --enable-gnutls \
    --enable-pipewire --enable-pa --smbd=/usr/sbin/smbd \
    --disable-docs --disable-gtk --disable-sdl --enable-vnc --disable-curses --disable-user --disable-werror
ninja -C build
ninja -C build install
strip --strip-unneeded /usr/bin/qemu-* /usr/libexec/qemu-bridge-helper /usr/lib/qemu/*.so

# The firmware of other processors is 200 MB nobody uses here
cd /usr/share/qemu
rm -fv edk2-aarch64-* edk2-riscv64-* edk2-loongarch64-* edk2-arm-* openbios-* opensbi-* skiboot.lid slof.bin \
    hppa-firmware* s390-ccw.img u-boot* palcode-clipper QEMU,* qemu_vga.ndrv npcm* ast27x0_bootrom.bin \
    hexagon* pnv-pnor.bin vof* qemu-nsis.bmp
rm -rf dtb
rm -fv firmware/*aarch64* firmware/*riscv64* firmware/*loongarch64* firmware/*arm*

# /dev/kvm is for everybody, as with other systems: it gives no access to
# anything but the processor. (systemd here is built to give it to a group.)
install -v -d /usr/lib/udev/rules.d
echo 'KERNEL=="kvm", MODE="0666", OPTIONS+="static_node=kvm"' > /usr/lib/udev/rules.d/65-kvm.rules
