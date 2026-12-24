# splash-notes - SplashOS Notes. Needs gtk4, splash_adwaita.
# Crates are vendored in the release tarball: offline build.
# Runtime tools: curl (syncing with the SplashOS account).
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -D -m755 target/release/splash-notes /usr/bin/splash-notes
install -v -D -m644 data/com.splashos.Notes.desktop /usr/share/applications/com.splashos.Notes.desktop
install -v -D -m644 data/com.splashos.Notes.svg /usr/share/icons/hicolor/scalable/apps/com.splashos.Notes.svg

# an older cache would hide the icon
gtk4-update-icon-cache -qtf /usr/share/icons/hicolor
