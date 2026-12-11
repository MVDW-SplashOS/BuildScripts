# greetd - login daemon (PAM, logind session, VT); the SplashOS login
# screen (splash-shell --greeter in cage) is its greeter. Rust; the crates are
# vendored by SourceStream at repack time (cargo_vendor in
# upstream-sources.yml), so the chroot build runs offline.
#
# patch/splashos_graphics_vt.patch: put the session VT in graphics mode
# and do not clear it - the kernel defers the fbcon takeover
# (splashos.bootlogo), and a text-mode VT + clear would blank the boot
# screen right before the greeter appears.
export CARGO_HOME="$PWD/.cargo-home"
export CARGO_NET_OFFLINE=true
cargo build --release --offline -p greetd

install -v -m755 target/release/greetd /usr/bin/greetd
sed 's|^ExecStart=greetd$|ExecStart=/usr/bin/greetd|' greetd.service \
    > /usr/lib/systemd/system/greetd.service
chmod 644 /usr/lib/systemd/system/greetd.service

# PAM: "greetd" for user logins (same stack as gdm-password), and
# "greetd-greeter" for the greeter account (no password, like GDM's
# gdm-launch-environment).
cat > /etc/pam.d/greetd << "PAM"
auth     requisite      pam_nologin.so
auth     required       pam_env.so
auth     required       pam_succeed_if.so uid >= 1000 quiet
auth     include        system-auth
auth     optional       pam_gnome_keyring.so
account  include        system-account
password include        system-password
session  required       pam_limits.so
session  include        system-session
session  optional       pam_gnome_keyring.so auto_start
PAM

cat > /etc/pam.d/greetd-greeter << "PAM"
auth     required       pam_succeed_if.so audit quiet_success user = greeter
auth     required       pam_env.so
auth     optional       pam_permit.so
account  required       pam_succeed_if.so audit quiet_success user = greeter
account  include        system-account
password required       pam_deny.so
session  required       pam_succeed_if.so audit quiet_success user = greeter
-session optional       pam_systemd.so
session  optional       pam_keyinit.so force revoke
session  optional       pam_permit.so
PAM
