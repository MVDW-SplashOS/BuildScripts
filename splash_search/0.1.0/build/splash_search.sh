# splash-search - finds files by what is in them, also in pictures and films;
# for the overview of SplashShell and for SplashFiles.
# Crates are vendored and the models that see are in the release tarball: offline
# build. Those that give pictures their tags are the package splash_search_names.
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -D -m755 target/release/splash-search /usr/bin/splash-search
install -v -d -m755 /usr/share/splash-search
install -v -m644 models/*.onnx models/tokenizer.model models.txt /usr/share/splash-search/
install -v -D -m644 data/splash-search.service /usr/lib/systemd/user/splash-search.service
install -v -d -m755 /usr/lib/systemd/user/graphical-session.target.wants
ln -svf ../splash-search.service /usr/lib/systemd/user/graphical-session.target.wants/
