# protobuf - Protocol Buffers and their compiler, protoc: splash_messages
# makes Signal's formats with it. Needs abseil_cpp (it would fetch its own).
cmake -B build -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=ON \
    -Dprotobuf_BUILD_TESTS=OFF \
    -Dprotobuf_LOCAL_DEPENDENCIES_ONLY=ON
cmake --build build
cmake --install build
