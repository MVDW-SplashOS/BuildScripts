# Twemoji - the emoji, the only emoji font of SplashOS. The pictures are from
# github.com/jdecked/twemoji (CC-BY 4.0), which publishes no font. This is the
# prebuilt one of github.com/JoeBlakeB/ttf-twemoji, also used by Arch Linux:
# building it needs the Python font toolchain. Bitmaps (CBDT), like Noto Color
# Emoji: GTK and Chromium both draw those in color.
echo "e7c433a9847eeae644a76bd6b915febd97f8e7835e66b538525e08d36de73fc3  Twemoji-17.0.3.ttf" | sha256sum -c - || exit 1
install -v -d -m755 /usr/share/fonts/twemoji
install -v -m644 Twemoji-17.0.3.ttf /usr/share/fonts/twemoji/Twemoji.ttf

# fontconfig's own list of emoji fonts does not know the name "Twemoji".
# Apps that ask for another emoji font by name (Noto Color Emoji, Apple Color
# Emoji) get "emoji" from 45-generic.conf, and so this one too.
install -v -d -m755 /usr/share/fontconfig/conf.avail /etc/fonts/conf.d
cat > /usr/share/fontconfig/conf.avail/52-splashos-twemoji.conf << "EOF"
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <description>Twemoji is the default emoji font</description>
  <alias binding="same"><family>emoji</family><prefer><family>Twemoji</family></prefer></alias>
</fontconfig>
EOF
ln -sfv ../../../usr/share/fontconfig/conf.avail/52-splashos-twemoji.conf \
    /etc/fonts/conf.d/52-splashos-twemoji.conf

fc-cache -f || true
