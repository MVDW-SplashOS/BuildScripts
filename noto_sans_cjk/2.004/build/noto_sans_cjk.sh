# Noto Sans CJK - Chinese, Japanese and Korean, which showed as boxes. One
# variable font (all weights and regions, 33 MB) of the release's zip.
install -v -d -m755 /usr/share/fonts/noto
font="$(find . -name 'NotoSansCJK-VF.otf.ttc' | head -n1)"
install -v -m644 "$font" /usr/share/fonts/noto/NotoSansCJK-VF.otf.ttc
fc-cache -f || true
