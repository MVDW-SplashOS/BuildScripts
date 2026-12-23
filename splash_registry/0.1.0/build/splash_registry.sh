# registry - the settings of the system in one tree, also for the Registry
# page of Settings. Needs glib2. Crates are vendored in the release tarball:
# offline build. Runtime tools: pkexec, systemctl, udevadm.
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -D -m755 target/release/registry /usr/bin/registry
install -v -d -m755 /usr/share/splashos/registry
install -v -m644 definitions/*.toml /usr/share/splashos/registry/
install -v -D -m644 data/com.splashos.registry.policy /usr/share/polkit-1/actions/com.splashos.registry.policy
install -v -D -m644 data/registry.bash /usr/share/bash-completion/completions/registry

# /etc is volatile: makes the changes again at boot
install -v -D -m644 data/splash-registry.service /usr/lib/systemd/system/splash-registry.service
systemctl enable splash-registry.service
