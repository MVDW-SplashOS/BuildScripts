# bcachefs-tools, buildmode 2: ONLY the bcachefs kernel module (bcachefs is
# out of tree since Linux 6.18), for the boot manager edition. The boot
# manager installs queued SplashOS updates onto the SplashOS partition,
# which is bcachefs by default; it mounts it with mount(8) alone - the
# kernel module is all it needs from this package (no tools, no Rust).
#
# Needs: linux (build tree in /usr/src/linux-<release>), gcc, make.

# no .git in a release tarball: the version comes from .version
echo 1.39.7 > .version

# the module source tree `make install` would put in /usr/src/bcachefs-*
src="$PWD/dkms-tree"
make DKMSDIR="$src" install_dkms

for build in /lib/modules/*/build; do
    krel=$(basename "$(dirname "$build")")
    [ -f "$build/Makefile" ] || { echo "no build tree for $krel" >&2; exit 1; }
    # KCFLAGS: see bcachefs_tools.sh (CONFIG_WERROR + gcc 16 -Wdangling-else)
    make -C "$build" M="$src" BCACHEFS_RUST=0 KCFLAGS=-Wno-dangling-else modules
    make -C "$build" M="$src" INSTALL_MOD_DIR=updates modules_install
    depmod -a "$krel"
    modinfo -k "$krel" bcachefs >/dev/null
done
