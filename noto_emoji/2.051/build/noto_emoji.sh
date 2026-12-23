# Noto Color Emoji - the emoji. The prebuilt font of the release: building it
# needs the Python font toolchain.
install -v -d -m755 /usr/share/fonts/noto
install -v -m644 fonts/NotoColorEmoji.ttf /usr/share/fonts/noto/NotoColorEmoji.ttf
fc-cache -f || true
