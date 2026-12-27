# splash-link - connects the computers of a SplashOS account: files, the
# clipboard and notifications; for SplashFiles, SplashSettings and SplashShell.
# Crates are vendored in the release tarball: offline build.
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -D -m755 target/release/splash-link /usr/bin/splash-link
install -v -D -m644 data/splash-link.service /usr/lib/systemd/user/splash-link.service
install -v -d -m755 /usr/lib/systemd/user/graphical-session.target.wants
ln -svf ../splash-link.service /usr/lib/systemd/user/graphical-session.target.wants/
