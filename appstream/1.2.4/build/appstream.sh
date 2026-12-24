# appstream - AppStream metadata library; libadwaita 1.5 requires it
# (About-window release/metadata parsing). The options mirror libadwaita's
# own subproject fallback (systemd/apidocs/install-docs/stemming/
# gir) plus the remaining optional backends the stack does
# not need. Requires gperf (base) and the xmlb/libcurl/libfyaml/libxml2
# libraries, all built earlier in this edition.
#
# No manual pages (they need xsltproc and the DocBook stylesheets), and no
# translated metainfo of appstream itself (that needs itstool): nothing here
# reads either.
python3 - <<'EOF'
p = 'data/meson.build'
s = open(p).read()
start = s.index("metainfo_with_relinfo = custom_target(")
end = s.index("# install appstream.conf default template")
open(p, 'w').write(s[:start] + s[end:])
EOF

meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dsystemd=false \
    -Dapidocs=false \
    -Dman=false \
    -Dinstall-docs=false \
    -Dstemming=false \
    -Dgir=false \
    -Dvapi=false \
    -Dcompose=false \
    -Dapt-support=false \
    -Dbash-completion=false \
    -Dqt=false

ninja -C build
ninja -C build install
