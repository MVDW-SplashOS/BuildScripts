# cargo-c - `cargo cbuild` / `cargo cinstall`: builds a Rust crate as a C
# library, with its header and pkg-config file. librsvg is built with it since
# 2.59. The source is the crates.io release, which has the lock file; crates
# are vendored at repack time (cargo_vendor: true). OpenSSL, curl and zlib are
# the ones of the system; libgit2 and libssh2 come with their crates.
export CARGO_HOME="$PWD/.cargo-home"
export CARGO_NET_OFFLINE=true

cargo build --release --offline --locked
install -v -m755 -t /usr/bin \
    target/release/cargo-{capi,cbuild,cinstall,ctest}
