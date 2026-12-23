# Noto Sans Math - mathematical operators and arrows that DejaVu lacks.
# Prebuilt font.
font="$(find . -path '*hinted/ttf/NotoSansMath-Regular.ttf' ! -path '*unhinted*')"
install -v -d -m755 /usr/share/fonts/noto
install -v -m644 "$font" /usr/share/fonts/noto/NotoSansMath-Regular.ttf
fc-cache -f || true
