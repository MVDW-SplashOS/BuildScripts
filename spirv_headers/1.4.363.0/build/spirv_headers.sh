# SPIRV-Headers - SPIR-V grammar headers (SPIRV-Tools, the LLVM SPIR-V
# translator and Mesa's CLC path).
cmake -S . -B build -G Ninja -DCMAKE_INSTALL_PREFIX=/usr
ninja -C build install
