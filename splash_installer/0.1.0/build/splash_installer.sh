# splash-installer - the SplashOS installer (libadwaita, run by cage on the
# live ISO) + its backend splashos-install (partitions, copies the SplashOS
# and boot manager images, writes the BLS entries and the firmware boot
# entry). Crates are vendored in the release tarball: offline build.
#
# Inert on an installed system: splash-installer.service only starts with
# `splashos.installer` on the kernel command line (the ISO's boot menu),
# and then greetd stands down (greetd.service.d/60-splash-installer.conf).
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -m755 target/release/splash-installer /usr/bin/splash-installer
install -v -m755 data/splashos-install /usr/bin/splashos-install

install -v -m644 data/splash-installer.service /usr/lib/systemd/system/splash-installer.service
install -v -d /usr/lib/systemd/system/graphical.target.wants
ln -sfv ../splash-installer.service /usr/lib/systemd/system/graphical.target.wants/splash-installer.service
install -v -d /usr/lib/systemd/system/greetd.service.d
install -v -m644 data/greetd-installer.conf /usr/lib/systemd/system/greetd.service.d/60-splash-installer.conf
install -v -m644 data/splash-installer.pam /etc/pam.d/splash-installer
