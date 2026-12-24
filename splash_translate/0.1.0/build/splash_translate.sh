# splash-translate - SplashOS Translate. Needs gtk4, splash_adwaita.
# Crates are vendored in the release tarball: offline build.
# Runtime tools: curl, to download languages.
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -D -m755 target/release/splash-translate /usr/bin/splash-translate
install -v -D -m644 data/com.splashos.Translate.desktop /usr/share/applications/com.splashos.Translate.desktop
install -v -D -m644 data/com.splashos.Translate.svg /usr/share/icons/hicolor/scalable/apps/com.splashos.Translate.svg

# an older cache would hide the icon
gtk4-update-icon-cache -qtf /usr/share/icons/hicolor
