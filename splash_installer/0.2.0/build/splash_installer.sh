# splash-installer - the SplashOS installer (libadwaita, run by cage on the
# live ISO) + its backend splashos-install (partitions, formats the SplashOS
# partitions as bcachefs (default) or btrfs, copies the SplashOS and boot
# manager images, writes the BLS entries and the firmware boot entry).
# Both are Rust binaries since 0.2.0 (the backend was a shell script).
# Crates are vendored in the release tarball: offline build.
#
# Runtime tools on the live image: util-linux (lsblk, sfdisk, wipefs,
# blkid, findmnt), e2fsprogs, dosfstools, squashfs_tools, efibootmgr,
# btrfs_progs, bcachefs_tools (+ the bcachefs module, see linux 7.1.8).
#
# Inert on an installed system: splash-installer.service only starts with
# `splashos.installer` on the kernel command line (the ISO's boot menu),
# and then greetd stands down (greetd.service.d/60-splash-installer.conf).
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -m755 target/release/splash-installer /usr/bin/splash-installer
install -v -m755 target/release/splashos-install /usr/bin/splashos-install

install -v -m644 data/splash-installer.service /usr/lib/systemd/system/splash-installer.service
install -v -d /usr/lib/systemd/system/graphical.target.wants
ln -sfv ../splash-installer.service /usr/lib/systemd/system/graphical.target.wants/splash-installer.service
install -v -d /usr/lib/systemd/system/greetd.service.d
install -v -m644 data/greetd-installer.conf /usr/lib/systemd/system/greetd.service.d/60-splash-installer.conf
install -v -m644 data/splash-installer.pam /etc/pam.d/splash-installer
