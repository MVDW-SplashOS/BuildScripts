# SplashIcons, the SplashOS icon theme (a fork of WhiteSur): SVG files, nothing
# to compile. Installs SplashIcons, SplashIcons-light and SplashIcons-dark;
# install.sh replaces what an earlier run installed.
# Needs adwaita_icon_theme (icons the theme does not have) and
# gsettings_desktop_schemas: the override below changes its default.
# -b: the bold panel icons, the thin ones are hard to see at 16 pixels.
./install.sh -b -d /usr/share/icons

install -v -d -m755 /usr/share/glib-2.0/schemas
cat > /usr/share/glib-2.0/schemas/50_splashos-icons.gschema.override << "EOF"
[org.gnome.desktop.interface]
icon-theme='SplashIcons'
EOF
glib-compile-schemas /usr/share/glib-2.0/schemas
