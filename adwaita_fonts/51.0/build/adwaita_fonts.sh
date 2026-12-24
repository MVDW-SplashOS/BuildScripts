# Adwaita Sans (an Inter) and Adwaita Mono (an Iosevka) - the SplashOS UI and
# monospace fonts, as in GNOME 48+. Prebuilt fonts, meson only copies them.
# Needs gsettings_desktop_schemas: the override below changes its defaults.
meson setup build --prefix=/usr --buildtype=release
ninja -C build install

# "sans-serif" and "monospace" are these too; without a rule both fell back
# to DejaVu Sans, a proportional font, also for monospace.
install -v -d -m755 /usr/share/fontconfig/conf.avail /etc/fonts/conf.d
cat > /usr/share/fontconfig/conf.avail/52-splashos-adwaita.conf << "EOF"
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <description>Adwaita Sans and Adwaita Mono are the default sans-serif and monospace fonts</description>
  <alias binding="same"><family>sans-serif</family><prefer><family>Adwaita Sans</family></prefer></alias>
  <alias binding="same"><family>system-ui</family><prefer><family>Adwaita Sans</family></prefer></alias>
  <alias binding="same"><family>monospace</family><prefer><family>Adwaita Mono</family></prefer></alias>
</fontconfig>
EOF
ln -sfv ../../../usr/share/fontconfig/conf.avail/52-splashos-adwaita.conf \
    /etc/fonts/conf.d/52-splashos-adwaita.conf

install -v -d -m755 /usr/share/glib-2.0/schemas
cat > /usr/share/glib-2.0/schemas/50_splashos-fonts.gschema.override << "EOF"
[org.gnome.desktop.interface]
font-name='Adwaita Sans 11'
document-font-name='Adwaita Sans 12'
monospace-font-name='Adwaita Mono 11'

[org.gnome.desktop.wm.preferences]
titlebar-font='Adwaita Sans Bold 11'
EOF
glib-compile-schemas /usr/share/glib-2.0/schemas

fc-cache -f || true
