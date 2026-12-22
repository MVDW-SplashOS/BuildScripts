# GSettings schemas shared by the GNOME desktop.
sed -i -r 's:"(/system):"/org/gnome\1:g' schemas/*.in

# accent-color can also be "none": no accent color (Settings' Appearance;
# the portal and SplashAdwaita know it)
sed -i 's/^  G_DESKTOP_ACCENT_COLOR_SLATE$/  G_DESKTOP_ACCENT_COLOR_SLATE,\n  G_DESKTOP_ACCENT_COLOR_NONE/' headers/gdesktop-enums.h
grep -q G_DESKTOP_ACCENT_COLOR_NONE headers/gdesktop-enums.h

meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dintrospection=true

ninja -C build
ninja -C build install

glib-compile-schemas /usr/share/glib-2.0/schemas
