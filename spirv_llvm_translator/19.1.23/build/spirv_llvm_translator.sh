# SPIRV-LLVM-Translator 19.x (matches LLVM 19.1.7): LLVM IR <-> SPIR-V
# (libLLVMSPIRVLib + llvm-spirv). libclc's SPIR-V targets and Mesa's
# intel-clc need it.
cmake -S . -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=ON \
    -DCMAKE_SKIP_INSTALL_RPATH=ON \
    -DLLVM_DIR=/usr/lib/cmake/llvm \
    -DLLVM_EXTERNAL_SPIRV_HEADERS_SOURCE_DIR=/usr \
    -DLLVM_SPIRV_INCLUDE_TESTS=OFF \
    -Wno-dev
ninja -C build
ninja -C build install
