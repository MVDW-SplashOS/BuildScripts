# splash-task-manager - SplashOS Task Manager. Needs gtk4, splash_adwaita.
# Crates are vendored in the release tarball: offline build.
# Runtime tools: pkexec (polkit), to end what is not the user's own.
export CARGO_HOME="$PWD/.cargo-home"
cargo build --release --offline

install -v -D -m755 target/release/splash-task-manager /usr/bin/splash-task-manager
install -v -D -m755 target/release/splash-task-manager-helper /usr/libexec/splash-task-manager-helper
install -v -D -m644 data/com.splashos.TaskManager.policy /usr/share/polkit-1/actions/com.splashos.TaskManager.policy
install -v -D -m644 data/com.splashos.TaskManager.desktop /usr/share/applications/com.splashos.TaskManager.desktop
install -v -D -m644 data/com.splashos.TaskManager.svg /usr/share/icons/hicolor/scalable/apps/com.splashos.TaskManager.svg

# the widget: SplashShell runs the script, D-Bus starts what draws it
install -v -D -m644 data/live/main.rhai /usr/share/splashos/live/com.splashos.TaskManager/main.rhai
install -v -D -m644 data/com.splashos.TaskManager.Renderer.service /usr/share/dbus-1/services/com.splashos.TaskManager.Renderer.service

# an older cache would hide the icon
gtk4-update-icon-cache -qtf /usr/share/icons/hicolor
