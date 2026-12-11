# Ghostty - the SplashOS terminal (GTK4/libadwaita, GPU rendered).
# 1.3.x is the newest series for the image's GTK 4.16 / libadwaita 1.6
# (1.4 needs GTK 4.18 + libadwaita 1.7) and builds with Zig 0.15.2.
#
# Offline: SourceStream's repack (zig_fetch in upstream-sources.yml) put
# every Zig dependency into zig-cache/p, and --system makes zig build use
# only that directory. The release tarball carries the prebuilt GTK
# resources, so blueprint-compiler is not needed.
#
# --system links every dependency the image has dynamically; the ones it
# does not have (glslang, spirv-cross, simdutf, highway, oniguruma) are
# built from the vendored sources with -fno-sys. -Dcpu=baseline: generic
# x86-64, not the build machine's CPU.
#
# Jobs: zig build runs one job per core; use SplashBuilder's -jN from
# MAKEFLAGS like the other big C++ builds.
jobs=$(printf '%s' "$MAKEFLAGS" | grep -oE -- '-j[0-9]+' | head -n1 | cut -c3-)
[ -n "$jobs" ] || jobs=$(nproc)

# With system freetype, Ghostty links "bzip2" by pkg-config name (Arch
# and Debian ship a bzip2.pc). Upstream bzip2 installs no .pc file and its
# library is libbz2, so zig falls back to -lbzip2 and the link fails.
# Provide the .pc for this build only.
mkdir -p .pkgconfig
cat > .pkgconfig/bzip2.pc <<'EOF'
prefix=/usr
libdir=${prefix}/lib
includedir=${prefix}/include

Name: bzip2
Description: A file compression library
Version: 1.0.8
Libs: -L${libdir} -lbz2
Cflags: -I${includedir}
EOF
export PKG_CONFIG_PATH="$PWD/.pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

# The HarfBuzz binding's ClusterLevel enum names
# HB_BUFFER_CLUSTER_LEVEL_GRAPHEMES, new in HarfBuzz 11; the image has
# 10.4. Ghostty itself only uses the .characters level, and every other
# hb_ symbol it uses exists in 10.4: give the enum member its HarfBuzz 11
# value (3) so the binding compiles against the older header.
sed -i 's/= c\.HB_BUFFER_CLUSTER_LEVEL_GRAPHEMES,/= 3, \/\/ HB_BUFFER_CLUSTER_LEVEL_GRAPHEMES (HarfBuzz >= 11)/' pkg/harfbuzz/buffer.zig
grep -q 'c\.HB_BUFFER_CLUSTER_LEVEL_GRAPHEMES' pkg/harfbuzz/buffer.zig && { echo "harfbuzz enum patch did not apply" >&2; exit 1; }

export ZIG_GLOBAL_CACHE_DIR="$PWD/.zig-global-cache"
export ZIG_LOCAL_CACHE_DIR="$PWD/.zig-local-cache"

zig build -j"$jobs" \
    --prefix /usr \
    --system "$PWD/zig-cache/p" \
    -Doptimize=ReleaseFast \
    -Dcpu=baseline \
    -Dpie=true \
    -Demit-docs=false \
    -fno-sys=glslang \
    -fno-sys=spirv-cross \
    -fno-sys=simdutf \
    -fno-sys=highway \
    -fno-sys=oniguruma

test -x /usr/bin/ghostty
