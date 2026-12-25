# splash-shell - the SplashOS desktop shell on Wayfire AND its login screen,
# one binary:
#   splash-shell                     GNOME-style top bar, Activities overview
#                                    (search, windows, dash, app grid), all
#                                    libadwaita layer-shell clients
#   splash-shell --greeter           the greetd greeter, run by cage (macOS-
#                                    style: Bing image of the day, clock,
#                                    avatars, Sleep/Restart/Shut Down); its
#                                    first frame is the boot screen's last
#                                    picture (boot-logo-static.raw from
#                                    splash_boot_screen)
#   splash-shell --update-wallpaper  refreshes the image of the day (timer)
# Also installs the session: the splash-session launcher (started through
# greetd after login), the default Wayfire config, the wayland-sessions
# entry, and the splash-overview Wayfire plugin (C++, the GNOME-style
# overview + dynamic workspaces). The crates are vendored inside the release
# tarball, so the build is offline.
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -m755 target/release/splash-shell /usr/bin/splash-shell
install -v -m755 data/splash-session /usr/bin/splash-session
install -v -D -m644 data/wayfire.ini /usr/share/splashos/wayfire.ini
install -v -D -m644 data/render-env /usr/share/splashos/render-env
# Started by wayfire.ini: brings up graphical-session.target, without which
# xdg-desktop-portal does not start. Older releases do not have it.
if [ -f data/splash-session.target ]; then
    install -v -D -m644 data/splash-session.target /usr/lib/systemd/user/splash-session.target
fi
install -v -D -m644 data/settings/com.splashos.Shell.json /usr/share/splashos/settings/com.splashos.Shell.json
# Defaults of the keyboard and touchpad settings. Older releases do not have it.
if [ -f data/10_splashos-input.gschema.override ]; then
    install -v -D -m644 data/10_splashos-input.gschema.override /usr/share/glib-2.0/schemas/10_splashos-input.gschema.override
    glib-compile-schemas /usr/share/glib-2.0/schemas
fi
install -v -D -m644 data/splashos.desktop /usr/share/wayland-sessions/splashos.desktop

# Daily background: splash-shell --update-wallpaper as the greeter user
# (the account and /var/lib/greeter come from desktop-gnome.yml).
install -v -m644 data/splash-greeter-wallpaper.service data/splash-greeter-wallpaper.timer \
    /usr/lib/systemd/system/
install -d /usr/lib/systemd/system/timers.target.wants
ln -sf ../splash-greeter-wallpaper.timer \
    /usr/lib/systemd/system/timers.target.wants/splash-greeter-wallpaper.timer

# Wayfire plugin (needs the wayfire package's headers/pkg-config)
meson setup plugin/build plugin --prefix=/usr --buildtype=release
ninja -C plugin/build
ninja -C plugin/build install
