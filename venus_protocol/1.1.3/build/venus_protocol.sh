# venus-protocol - how Vulkan is sent out of a virtual machine. Headers for the
# venus driver of Mesa, which would fetch them with git in the middle of the build.
meson setup build --prefix=/usr --buildtype=release
ninja -C build install
