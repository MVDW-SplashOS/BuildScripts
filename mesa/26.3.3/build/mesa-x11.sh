# mesa, buildmode 2 (desktop-gnome): adds the X11 platform + GLX (Xwayland,
# GTK3/X11 apps), the hardware GPU drivers and virgl (virtio-gpu 3D in
# QEMU/KVM) - and, with LLVM (llvm package), llvmpipe: the fast CPU
# renderer used when there is no GPU acceleration (softpipe stays as a last
# resort). Mode 1 is the bootloader's Wayland-only build (llvmpipe only).
#
# GPU drivers (laptops/desktops of the last ~10+ years):
#   iris      Intel Gen8+ (Broadwell .. Lunar Lake / Arc)
#   crocus    Intel Gen4-7.5 (older, up to Haswell)
#   radeonsi  AMD GCN and newer (needs LLVM with the AMDGPU target + libelf)
#   r600      older AMD/ATI (HD 2000 - HD 6000)
#   nouveau   NVIDIA (open driver)
# Video decoding on the GPU (VA-API, libva package) for AMD, nouveau and
# virgl: VP9, AV1, H.264 and H.265. Decoders only, as in our FFmpeg: no
# encoders for the patented ones. Intel's is a driver of its own
# (intel_media_driver).
# Vulkan (needs vulkan_headers, vulkan_loader and glslang): radv for AMD, anv and
# hasvk for Intel, and venus.
#
# In a virtual machine with 3D (QEMU with virglrenderer: Virtuals, GNOME Boxes)
# the graphics card of the computer outside draws. The drivers for that:
#   virgl           OpenGL, sent out as commands
#   venus (virtio)  Vulkan, sent out as commands
#   amdgpu-virtio, intel-virtio: radeonsi/radv and iris/anv themselves, talking
#     to the kernel outside ("native context"): nearly the speed of the real card
# Intel needs mesa-clc (built here: clang + SPIRV-LLVM-Translator +
# SPIRV-Tools packages) and libdrm buildmode 2 (intel/amdgpu/radeon/nouveau).
# mesa - meson build. Software rendering only: softpipe is the LLVM-free
# gallium driver (llvmpipe would require an LLVM build). Wayland/EGL/GBM
# platform for cage + GTK; no GLX/X11, no vulkan, no hardware drivers.
# python mako + pyyaml must be installed before (both are meson setup
# hard requirements).
#
# 25.0.1 rather than 24.3.4: glibc >= 2.41 ships its own C11 threads
# (stdlib.h declares once_flag/call_once), which conflicts with the
# vendored src/c11 shim 24.3.4 still compiled. 25.0.1 uses the system
# <threads.h> when the libc provides thrd_create (with_c11_threads) and
# drops threads_posix.c from the build - but upstream gates that path
# to Android only ("if with_platform_android"), so on glibc the vendored
# shim still conflicts. Open the gate on any system where thrd_create
# exists (the exact line is unique in meson.build; after the rewrite the
# pattern no longer matches, so the sed is a no-op on a re-run).
sed -i 's/^  if with_platform_android$/  if true/' meson.build

# With the system C11 threads enabled, glibc's mtx_t is an opaque union
# (layout-identical to pthread_mutex_t but a distinct C type), and
# cnd_monotonic.c passes the C11 mtx_t straight to pthread_cond_wait/
# timedwait. Upstream only exercises this path on Android (plain typedef)
# so it never noticed. Cast to the pthread type - the unions are
# bit-compatible (this is what glibc's own cnd_timedwait does internally).
sed -i 's|pthread_cond_timedwait(&cond->cond, mtx, abs_time)|pthread_cond_timedwait(\&cond->cond, (pthread_mutex_t *)mtx, abs_time)|' src/util/cnd_monotonic.c
sed -i 's|pthread_cond_wait(&cond->cond, mtx)|pthread_cond_wait(\&cond->cond, (pthread_mutex_t *)mtx)|' src/util/cnd_monotonic.c

# Same union/type mismatch in egl_dri2.c: the only pthread call on a C11
# cnd_t in the tree (the rest of the file uses the C11 API, and glibc's
# own C11 wrappers cast the union the same way).
sed -i 's|pthread_cond_init(&dri2_sync->cond, &attr)|pthread_cond_init((pthread_cond_t *)\&dri2_sync->cond, \&attr)|' src/egl/drivers/dri2/egl_dri2.c

# GLES1 is on for EGL, not for programs: a program that asks EGL for a
# configuration without saying for which API gets the ones for GLES1 (the
# default in the EGL standard), and GTK asks like that. Mesa 25 listed GLES1
# even when built without it; since 26 there would be none, and every GTK app
# would draw without OpenGL ("No EGL configuration available", no video).
meson setup build-x11 \
    --prefix=/usr \
    --buildtype=release \
    -Dgallium-drivers=iris,crocus,radeonsi,r600,nouveau,llvmpipe,softpipe,virgl \
    -Dllvm=enabled \
    -Dshared-llvm=enabled \
    -Dplatforms=x11,wayland \
    -Dglx=dri \
    -Degl=enabled \
    -Dgbm=enabled \
    -Dgles1=enabled \
    -Dvulkan-drivers=amd,intel,intel_hasvk,virtio \
    -Damdgpu-virtio=true \
    -Dintel-virtio-experimental=true \
    -Dgallium-va=enabled \
    -Dvideo-codecs=all_free,h264dec,h265dec \
    -Dglvnd=enabled \
    -Dbuild-tests=false

ninja -C build-x11
ninja -C build-x11 install
