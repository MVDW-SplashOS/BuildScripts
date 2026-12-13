# par2cmdline - par2: checks files against PAR 2.0 recovery data and repairs
# them. SplashOS Downloads repairs Usenet downloads with it (missing
# articles). Since 2.0.0 it builds with CMake (cmake is in desktop-splash).
cmake -B build-cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr -DPAR2_BUILD_TESTS=OFF
cmake --build build-cmake -j"$(nproc)"
cmake --install build-cmake

par2 --version
