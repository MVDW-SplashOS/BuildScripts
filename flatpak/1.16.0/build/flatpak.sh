# flatpak - THE package manager of SplashOS Desktop.
#
#   - system installs go to /var/lib/flatpak, which is on the persistent
#     splashos-data partition (the image root itself is read-only);
#   - members of "wheel" may manage system Flatpaks through the polkit-
#     authorized system helper;
#   - bubblewrap, xdg-dbus-proxy and fusermount3 come from their own
#     packages instead of flatpak's bundled copies;
#   - libcurl HTTP backend (no libsoup in desktop-base).
#
# wayland_security_context / xauth / dconf need libraries from the session
# layer, which is built after this one; they are disabled here.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    --sysconfdir=/etc \
    --localstatedir=/var \
    -Dsystem_install_dir=/var/lib/flatpak \
    -Dsystem_bubblewrap=bwrap \
    -Dsystem_dbus_proxy=xdg-dbus-proxy \
    -Dsystem_fusermount=fusermount3 \
    -Dsystem_helper=enabled \
    -Dprivileged_group=wheel \
    -Dhttp_backend=curl \
    -Dsystemd=enabled \
    -Dseccomp=enabled \
    -Dlibzstd=enabled \
    -Dmalcontent=disabled \
    -Ddconf=disabled \
    -Dwayland_security_context=disabled \
    -Dxauth=disabled \
    -Dselinux_module=disabled \
    -Dgir=disabled \
    -Dgtkdoc=disabled \
    -Ddocbook_docs=disabled \
    -Dman=disabled \
    -Dtests=false \
    -Dinstalled_tests=false

ninja -C build
ninja -C build install

# The commands of installed apps (splashos-commands-1.patch) in the PATH. They
# come before the system's: the trigger leaves the system's own names alone,
# except for build tools, where the installed one should win. The last two are
# where "cargo install" and "go install" put programs.
cat > /etc/profile.d/flatpak-commands.sh << "EOF"
for dir in /var/lib/flatpak/commands "${XDG_DATA_HOME:-$HOME/.local/share}/flatpak/commands" "$HOME/.local/bin"; do
    case ":$PATH:" in *":$dir:"*) ;; *) PATH="$dir:$PATH" ;; esac
done
for dir in "$HOME/.cargo/bin" "$HOME/go/bin"; do
    case ":$PATH:" in *":$dir:"*) ;; *) PATH="$PATH:$dir" ;; esac
done
export PATH
unset dir
EOF
# the same for what systemd starts in the user's session
install -dv /usr/lib/environment.d
cat > /usr/lib/environment.d/60-flatpak-commands.conf << "EOF"
PATH=$HOME/.local/bin:$HOME/.local/share/flatpak/commands:/var/lib/flatpak/commands:${PATH:-/usr/bin:/usr/sbin}:$HOME/.cargo/bin:$HOME/go/bin
EOF
