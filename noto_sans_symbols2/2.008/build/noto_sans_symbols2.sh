# Noto Sans Symbols 2 - media controls, arrows, box and terminal symbols that
# DejaVu lacks (U+23BF and U+23FA in Claude Code, for one). Prebuilt fonts.
# (SourceStream unpacks the zip with or without its top folder.)
font="$(find . -path '*hinted/ttf/NotoSansSymbols2-Regular.ttf' ! -path '*unhinted*')"
install -v -d -m755 /usr/share/fonts/noto
install -v -m644 "$font" /usr/share/fonts/noto/NotoSansSymbols2-Regular.ttf
fc-cache -f || true
