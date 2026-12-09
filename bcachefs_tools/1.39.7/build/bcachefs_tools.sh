# bcachefs-tools - bcachefs, mkfs/fsck/mount.bcachefs, the udev rules and
# the dracut module (90bcachefs: mount helper + module in the initramfs),
# and the bcachefs kernel module itself: bcachefs is out of tree since
# Linux 6.18 and ships in this package as DKMS source.
#
# The SplashOS installer formats root, logs and data as bcachefs by
# default; an installed system then mounts its root from the initramfs
# (rootfstype=bcachefs), so the module must be in it.
#
# Rust: the crates are vendored at repack time (cargo_vendor: true); the
# bindings are generated with the bindgen crate against libclang
# (clang 19 is in the image). The kernel module is built WITHOUT its Rust
# parts (BCACHEFS_RUST=0): our kernel has no CONFIG_RUST and the C side
# owns all entry points.
#
# Needs: linux (build tree in /usr/src/linux-<release>, see its build
# script), util_linux (blkid, uuid), userspace_rcu, libsodium, zlib, lz4,
# zstd, systemd (libudev), keyutils, libunwind, libaio, fuse3, valgrind
# (headers), clang, rust, dracut.
export CARGO_HOME="$PWD/.cargo-home"
export CARGO_NET_OFFLINE=true

# no .git in a release tarball: the version comes from .version
echo 1.39.7 > .version

make PREFIX=/usr
make PREFIX=/usr install

# dracut builds hostonly by default, and the image is built on an ext4
# partition: 90bcachefs's check() would leave bcachefs out. Forcing the
# module makes dracut skip the host check (and its installkernel() adds
# the kernel module), so a bcachefs root installed by splash-installer
# can be mounted from the image's initramfs.
install -v -d /etc/dracut.conf.d
cat > /etc/dracut.conf.d/50-splashos-bcachefs.conf << "CONF"
# splash_installer formats SplashOS as bcachefs (default) or btrfs; the
# initramfs must mount either (btrfs is built into the kernel).
add_dracutmodules+=" bcachefs "
CONF

# ---- the kernel module, against every installed kernel's build tree ----
src=/usr/src/bcachefs-1.39.7
for build in /lib/modules/*/build; do
    krel=$(basename "$(dirname "$build")")
    [ -f "$build/Makefile" ] || { echo "no build tree for $krel" >&2; exit 1; }
    # KCFLAGS: the kernel is built with CONFIG_WERROR, and gcc 16 reports
    # bcachefs's `if (...) scoped_guard(...) ...; else` as -Wdangling-else
    # (the macro expands to a for loop; the code is correct)
    make -C "$build" M="$src" BCACHEFS_RUST=0 KCFLAGS=-Wno-dangling-else modules
    make -C "$build" M="$src" INSTALL_MOD_DIR=updates modules_install
    make -C "$build" M="$src" clean
    depmod -a "$krel"
    modinfo -k "$krel" bcachefs >/dev/null
    # the initramfs of an installed system mounts a bcachefs root
    dracut --force --kver "$krel" "/boot/initramfs-$krel.img"
done
