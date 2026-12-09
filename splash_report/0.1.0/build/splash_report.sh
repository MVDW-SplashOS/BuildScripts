# splash-report - SplashOS problem reporting: crashes (systemd-coredump),
# failed services, kernel errors and failed system updates, redacted and
# sent to https://diagnostics.splashos.com by splash-report.timer (hourly,
# as root) when the user allows it (Settings > Privacy).
# Crates are vendored in the release tarball: offline build.
#
# Runtime tools: systemd (coredumpctl, journalctl, systemctl,
# systemd-id128), curl, NetworkManager (nmcli: network names to redact),
# splash-update (splash_settings) for the update result.
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -m755 target/release/splash-report /usr/bin/splash-report
install -v -m644 data/splash-report.service /usr/lib/systemd/system/splash-report.service
install -v -m644 data/splash-report.timer /usr/lib/systemd/system/splash-report.timer
install -v -d /usr/lib/systemd/system/timers.target.wants
ln -sfv ../splash-report.timer /usr/lib/systemd/system/timers.target.wants/splash-report.timer
install -v -m644 data/com.splashos.report.policy /usr/share/polkit-1/actions/com.splashos.report.policy

# The default: on for development builds, off for releases. The user's
# choice (Settings > Privacy) goes to /etc/splashos/report.conf and wins.
version_id=$(. /etc/os-release 2>/dev/null; echo "${VERSION_ID:-}")
case "$version_id" in
    dev-*|*dev*|*alpha*|*beta*|*rc*|"") enabled=yes ;;
    *) enabled=no ;;
esac
install -v -d /usr/share/splashos
sed "s/^enabled=.*/enabled=$enabled/" data/report.conf > /usr/share/splashos/report.conf
chmod 644 /usr/share/splashos/report.conf
echo "splash-report: problem reporting $enabled by default (VERSION_ID=$version_id)"
