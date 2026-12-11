# Wayfire - the SplashOS desktop compositor (the shell, splash-shell, is a
# set of layer-shell clients on top of it). Built with the wlroots 0.19,
# wf-config, wf-utils and wf-touch subprojects the release tarball bundles:
# the image's own wlroots is 0.18 (for cage) and wlroots installs
# versioned, so both coexist. (0.11 needs wlroots 0.20, which needs newer
# libdrm and wayland-protocols than the image has.) Same wlroots profile as the image's: DRM +
# libinput backends, GLES2, no Xwayland (Wayland-only desktop). werror off
# for wlroots like the image's own wlroots build: GCC 16 warns
# (discarded-qualifiers) in xcursor.c.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Duse_system_wlroots=disabled \
    -Duse_system_wfconfig=disabled \
    -Dxwayland=disabled \
    -Dtests=disabled \
    -Dwlroots:werror=false \
    -Dwlroots:backends=drm,libinput \
    -Dwlroots:renderers=gles2 \
    -Dwlroots:xwayland=disabled \
    -Dwlroots:examples=false

ninja -C build
ninja -C build install
