# libfyaml - YAML 1.2 library, which appstream reads its YAML metadata with
# (since 1.1; before that: libyaml)
./configure --prefix=/usr \
    --disable-static

make
make install
