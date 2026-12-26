# splash-virtuals - SplashOS Virtuals, virtual machines. Needs gtk4, splash_adwaita.
# Crates are vendored in the release tarball: offline build.
# Runtime tools: qemu, swtpm, curl, polkit (pkexec), iproute2 and acl for its helper.
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -D -m755 target/release/splash-virtuals /usr/bin/splash-virtuals
install -v -D -m755 target/release/splash-virtuals-helper /usr/libexec/splash-virtuals-helper
install -v -D -m644 data/com.splashos.Virtuals.policy /usr/share/polkit-1/actions/com.splashos.Virtuals.policy
install -v -D -m644 data/com.splashos.Virtuals.desktop /usr/share/applications/com.splashos.Virtuals.desktop
install -v -D -m644 data/com.splashos.Virtuals.svg /usr/share/icons/hicolor/scalable/apps/com.splashos.Virtuals.svg

# an older cache would hide the icon
gtk4-update-icon-cache -qtf /usr/share/icons/hicolor
