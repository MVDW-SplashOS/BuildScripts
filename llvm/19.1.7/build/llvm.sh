# LLVM - for Mesa: llvmpipe (the fast CPU renderer, instead of softpipe)
# and later the AMD drivers (radeonsi needs the AMDGPU target). 19.x is the
# newest series Mesa 25.0's gallivm supports.
#
# Built from the llvm-project monorepo tarball (it carries cmake/ and
# third-party/ next to llvm/). One shared libLLVM, RTTI on (Mesa expects
# it), no tests/benchmarks/examples/docs.
#
# Jobs: ninja ignores MAKEFLAGS and would run one job per core, but the
# AMDGPU tablegen and C++ jobs take 1-2 GB each - with 12 jobs on 16 GB
# llvm-tblgen got OOM-killed (exit 137). Use SplashBuilder's -jN from
# MAKEFLAGS (2 GiB of RAM+swap per job), or the same rule here; links are
# capped at 2 (linking libLLVM takes several GB each).
jobs=$(printf '%s' "$MAKEFLAGS" | grep -oE -- '-j[0-9]+' | head -n1 | cut -c3-)
if [ -z "$jobs" ]; then
    mem_kib=$(awk '/^(MemTotal|SwapTotal):/ {s += $2} END {print s + 0}' /proc/meminfo)
    jobs=$(( mem_kib / (2 * 1024 * 1024) ))
    [ "$jobs" -gt "$(nproc)" ] && jobs=$(nproc)
    [ "$jobs" -lt 1 ] && jobs=1
fi
echo "llvm: building with $jobs jobs"

cmake -S llvm -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_BUILD_TYPE=Release \
    -DLLVM_TARGETS_TO_BUILD="host;AMDGPU" \
    -DLLVM_BUILD_LLVM_DYLIB=ON \
    -DLLVM_LINK_LLVM_DYLIB=ON \
    -DLLVM_ENABLE_RTTI=ON \
    -DLLVM_ENABLE_FFI=OFF \
    -DLLVM_ENABLE_LIBXML2=OFF \
    -DLLVM_ENABLE_ASSERTIONS=OFF \
    -DLLVM_INCLUDE_TESTS=OFF \
    -DLLVM_INCLUDE_BENCHMARKS=OFF \
    -DLLVM_INCLUDE_EXAMPLES=OFF \
    -DLLVM_INCLUDE_DOCS=OFF \
    -DLLVM_INSTALL_UTILS=OFF \
    -DLLVM_PARALLEL_COMPILE_JOBS="$jobs" \
    -DLLVM_PARALLEL_LINK_JOBS=2 \
    -Wno-dev

ninja -C build -j "$jobs"
ninja -C build install
