# bindgen-cli - the `bindgen` command (Rust FFI bindings from C headers,
# through libclang). bcachefs-tools runs it at build time for the Rust
# bindings to its C code (fs/build.rs). The source is the crates.io
# release; crates are vendored at repack time (cargo_vendor: true).
export CARGO_HOME="$PWD/.cargo-home"
export CARGO_NET_OFFLINE=true

cargo build --release --offline --locked
install -v -m755 target/release/bindgen /usr/bin/bindgen
