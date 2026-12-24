# Wayfire - the SplashOS desktop compositor (the shell, splash-shell, is a
# set of layer-shell clients on top of it). Built with the wlroots 0.20,
# wf-config, wf-utils and wf-touch subprojects the release tarball bundles;
# the image's own wlroots (for cage) has other patches. DRM + libinput
# backends, GLES2, no Xwayland (Wayland-only desktop). werror off for wlroots
# like the image's own wlroots build: GCC 16 warns (discarded-qualifiers) in
# xcursor.c.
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
