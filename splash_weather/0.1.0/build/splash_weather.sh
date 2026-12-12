# splash-weather - SplashOS Weather. Needs gtk4, splash_adwaita.
# Crates are vendored in the release tarball: offline build.
# Runtime tools: curl.
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -D -m755 target/release/splash-weather /usr/bin/splash-weather
install -v -D -m644 data/com.splashos.Weather.desktop /usr/share/applications/com.splashos.Weather.desktop
install -v -D -m644 data/com.splashos.Weather.svg /usr/share/icons/hicolor/scalable/apps/com.splashos.Weather.svg

# an older cache would hide the icon
gtk4-update-icon-cache -qtf /usr/share/icons/hicolor
