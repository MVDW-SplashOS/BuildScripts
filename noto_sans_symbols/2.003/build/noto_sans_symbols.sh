# Noto Sans Symbols - enclosed characters, technical and other symbols that
# DejaVu lacks. Prebuilt fonts; regular and bold only.
install -v -d -m755 /usr/share/fonts/noto
for w in Regular Bold; do
    font="$(find . -path "*hinted/ttf/NotoSansSymbols-$w.ttf" ! -path '*unhinted*')"
    install -v -m644 "$font" "/usr/share/fonts/noto/NotoSansSymbols-$w.ttf"
done
fc-cache -f || true
