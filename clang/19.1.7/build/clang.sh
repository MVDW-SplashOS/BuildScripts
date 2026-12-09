# clang - built standalone against the installed LLVM 19.1.7 (llvm package,
# same monorepo tarball), so LLVM is not rebuilt. Needed by Mesa's Intel
# drivers: iris/crocus compile internal shaders with intel-clc, which uses
# clang + libclc + SPIRV-LLVM-Translator. Shared libclang-cpp, no static
# analyzer/ARC migrator, no tests/docs.
# ninja ignores the builder's MAKEFLAGS job cap: take -jN from it (2 GiB
# of RAM+swap per job otherwise), like the llvm package.
jobs=$(printf '%s' "$MAKEFLAGS" | grep -oE -- '-j[0-9]+' | head -n1 | cut -c3-)
if [ -z "$jobs" ]; then
    mem_kib=$(awk '/^(MemTotal|SwapTotal):/ {s += $2} END {print s + 0}' /proc/meminfo)
    jobs=$(( mem_kib / (2 * 1024 * 1024) ))
    [ "$jobs" -gt "$(nproc)" ] && jobs=$(nproc)
    [ "$jobs" -lt 1 ] && jobs=1
fi
echo "clang: building with $jobs jobs"
cmake -S clang -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_BUILD_TYPE=Release \
    -DLLVM_DIR=/usr/lib/cmake/llvm \
    -DLLVM_TABLEGEN_EXE=/usr/bin/llvm-tblgen \
    -DLLVM_LINK_LLVM_DYLIB=ON \
    -DCLANG_LINK_CLANG_DYLIB=ON \
    -DLLVM_ENABLE_RTTI=ON \
    -DCLANG_ENABLE_ARCMT=OFF \
    -DCLANG_ENABLE_STATIC_ANALYZER=OFF \
    -DCLANG_INCLUDE_TESTS=OFF \
    -DCLANG_INCLUDE_DOCS=OFF \
    -DCLANG_BUILD_EXAMPLES=OFF \
    -DLLVM_INCLUDE_TESTS=OFF \
    -DLLVM_PARALLEL_COMPILE_JOBS="$jobs" \
    -DLLVM_PARALLEL_LINK_JOBS=2 \
    -Wno-dev
ninja -C build -j "$jobs"
ninja -C build install
