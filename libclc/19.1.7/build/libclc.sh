# libclc 19.1.7 (LLVM monorepo) - the OpenCL C library Mesa's CLC
# compilers link against. Only the SPIR-V flavours Mesa uses
# (spirv-mesa3d-, spirv64-mesa3d-); built with clang + llvm-spirv.
cmake -S libclc -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_BUILD_TYPE=Release \
    -DLLVM_DIR=/usr/lib/cmake/llvm \
    -DLIBCLC_TARGETS_TO_BUILD="spirv-mesa3d-;spirv64-mesa3d-" \
    -Wno-dev
ninja -C build
ninja -C build install
