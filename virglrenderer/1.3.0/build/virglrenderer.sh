# virglrenderer - what a virtual machine draws, on the graphics card of this
# computer, for QEMU: OpenGL (virgl), Vulkan (venus, by virgl_render_server), and
# the native drivers for AMD and Intel in the machine (drm-renderers). video: it
# also decodes videos.
meson setup build --prefix=/usr --libexecdir=libexec --buildtype=release -Dtests=false \
    -Dvenus=true -Ddrm-renderers=amdgpu-experimental,i915-experimental -Dvideo=true
ninja -C build install
