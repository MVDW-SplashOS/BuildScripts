# splash-settings - SplashOS Settings (libadwaita): Wi-Fi & network,
# Bluetooth, displays, sound, appearance, devices, date & time, system
# update, privacy, about. The Displays page drives splash_shell's
# splash-displays Wayfire plugin.
# splash-update is its root helper (pkexec): it stages a downloaded system
# image or patch and queues it on the boot manager partition, where the
# Splash Boot Manager installs it at the next start.
# Crates are vendored in the release tarball: offline build.
#
# Runtime tools: NetworkManager (nmcli), bluez (bluetoothctl, busctl),
# PipeWire/pulse (pactl), gsettings, systemd (timedatectl, hostnamectl),
# curl (update downloads), squashfs_tools (unsquashfs), util-linux,
# polkit (pkexec). The Privacy panel talks to splash-report (splash_report).
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -m755 target/release/splash-settings /usr/bin/splash-settings
install -v -m755 target/release/splash-update /usr/bin/splash-update

install -v -m644 data/com.splashos.Settings.desktop /usr/share/applications/com.splashos.Settings.desktop
if [ -f data/com.splashos.Settings.svg ]; then
    install -v -D -m644 data/com.splashos.Settings.svg /usr/share/icons/hicolor/scalable/apps/com.splashos.Settings.svg
fi
# D-Bus activation: apps open a panel of Settings over D-Bus (show-panel).
# Older releases do not have the file.
if [ -f data/com.splashos.Settings.service ]; then
    install -v -m644 data/com.splashos.Settings.service /usr/share/dbus-1/services/com.splashos.Settings.service
fi
install -v -m644 data/com.splashos.update.policy /usr/share/polkit-1/actions/com.splashos.update.policy
install -v -m644 data/50-splashos-settings.rules /usr/share/polkit-1/rules.d/50-splashos-settings.rules

# Accounts: apps ask this service for the account of Settings -> Accounts.
# Older releases do not have it.
if [ -f target/release/splash-accounts ]; then
    install -v -m755 target/release/splash-accounts /usr/bin/splash-accounts
    install -v -m644 data/com.splashos.Accounts.service /usr/share/dbus-1/services/com.splashos.Accounts.service
fi

# syncs the SplashOS account now and then, for every user who has one
if [ -f data/splash-accounts-sync.timer ]; then
    install -v -D -m644 data/splash-accounts-sync.service /usr/lib/systemd/user/splash-accounts-sync.service
    install -v -D -m644 data/splash-accounts-sync.timer /usr/lib/systemd/user/splash-accounts-sync.timer
    install -v -d /usr/lib/systemd/user/timers.target.wants
    ln -svf ../splash-accounts-sync.timer /usr/lib/systemd/user/timers.target.wants/
fi
# and at once when an app was installed or removed
# Started by the sync: apps that are sent to this computer come at once.
if [ -f data/splash-accounts-wait.service ]; then
    install -v -D -m644 data/splash-accounts-wait.service /usr/lib/systemd/user/splash-accounts-wait.service
fi
if [ -f data/splash-accounts-sync.path ]; then
    install -v -D -m644 data/splash-accounts-sync.path /usr/lib/systemd/user/splash-accounts-sync.path
    install -v -d /usr/lib/systemd/user/paths.target.wants
    ln -svf ../splash-accounts-sync.path /usr/lib/systemd/user/paths.target.wants/
fi

# Devices page: its root helper, and what keeps switched off devices off at
# boot (service) and when they are plugged in (udev rule). Older releases do
# not have it.
if [ -f target/release/splash-devices ]; then
    install -v -m755 target/release/splash-devices /usr/bin/splash-devices
    install -v -m644 data/com.splashos.devices.policy /usr/share/polkit-1/actions/com.splashos.devices.policy
    install -v -m644 data/61-splashos-devices.rules /usr/lib/udev/rules.d/61-splashos-devices.rules
    install -v -m644 data/splash-devices.service /usr/lib/systemd/system/splash-devices.service
    systemctl enable splash-devices.service
fi

# Additional drivers (Devices page): the root helper, what puts them in place at
# boot and prepares them for a new kernel, the list of them, and telling users
# about one. modprobe asks it before it loads nouveau. Older releases do not
# have it.
if [ -f target/release/splash-drivers ]; then
    install -v -m755 target/release/splash-drivers /usr/bin/splash-drivers
    install -v -m644 data/com.splashos.drivers.policy /usr/share/polkit-1/actions/com.splashos.drivers.policy
    install -v -D -m644 data/splashos-drivers.conf /usr/lib/modprobe.d/splashos-drivers.conf
    install -v -m644 data/62-splashos-drivers.rules /usr/lib/udev/rules.d/62-splashos-drivers.rules
    install -v -m644 data/splash-drivers.service data/splash-drivers-rebuild.service \
        data/splash-drivers-refresh.service data/splash-drivers-refresh.timer /usr/lib/systemd/system/
    systemctl enable splash-drivers.service splash-drivers-rebuild.service splash-drivers-refresh.timer
    install -v -d /usr/lib/systemd/user/timers.target.wants /usr/lib/systemd/user/paths.target.wants
    install -v -m644 data/splash-drivers-notify.service data/splash-drivers-notify.timer \
        data/splash-drivers-notify.path /usr/lib/systemd/user/
    ln -svf ../splash-drivers-notify.timer /usr/lib/systemd/user/timers.target.wants/
    ln -svf ../splash-drivers-notify.path /usr/lib/systemd/user/paths.target.wants/
    # installing them without a question, once that is switched on, and telling
    # how it goes. The list and the recipes are in the image too, for a Wi-Fi
    # card that needs one before there is a connection.
    if [ -f data/splash-drivers-auto.service ]; then
        install -v -m644 data/splash-drivers-auto.service /usr/lib/systemd/system/
        install -v -m644 data/splash-drivers-follow.service data/splash-drivers-follow.path /usr/lib/systemd/user/
        ln -svf ../splash-drivers-follow.path /usr/lib/systemd/user/paths.target.wants/
        rm -rf /usr/share/splashos/drivers
        install -v -d /usr/share/splashos
        cp -rv data/drivers /usr/share/splashos/drivers
        chmod -R u=rwX,go=rX /usr/share/splashos/drivers
    fi
fi

# Accounts page: the root helper for who can log in, and the service that puts
# the accounts back at boot (/etc is volatile). Older releases do not have it.
if [ -f target/release/splash-users ]; then
    install -v -m755 target/release/splash-users /usr/bin/splash-users
    install -v -m644 data/com.splashos.users.policy /usr/share/polkit-1/actions/com.splashos.users.policy
    install -v -m644 data/splash-users.service /usr/lib/systemd/system/splash-users.service
    systemctl enable splash-users.service
fi

# where staged updates wait when /var is persistent (the data partition)
install -v -d -m755 /var/lib/splashos/updates
