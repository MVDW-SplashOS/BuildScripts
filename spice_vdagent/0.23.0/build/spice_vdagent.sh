# spice-vdagent - makes the desktop follow the window of a virtual machine:
# SPICE viewers (virt-manager, virt-viewer, GNOME Boxes) only tell QEMU the size
# of their window once an agent answers in the guest. QEMU then gives it to the
# virtual screen, and Wayfire takes it (patch of the wayfire recipe). Also files
# dragged into the window. On other computers nothing of it runs: a udev rule
# starts it for the SPICE port.
#
# While it runs the pointer comes through it as well (uinput), which is why it
# has to know the size of the screen. The patch makes that work without an X
# server and tells of every change. Copy and paste need X11: not here.
#
# The compiler of today finds more than upstream's -Werror allows.
./configure --prefix=/usr --sbindir=/usr/sbin --sysconfdir=/etc --localstatedir=/var \
    --with-session-info=systemd --with-init-script=systemd --with-gtk4
make -j"$(nproc)" CFLAGS="-O2 -Wno-error"
make install CFLAGS="-O2 -Wno-error"

# the user service starts it, not the autostart of other desktops
rm -f /etc/xdg/autostart/spice-vdagent.desktop /usr/share/gdm/autostart/LoginWindow/spice-vdagent.desktop \
    /usr/share/gdm/greeter/autostart/spice-vdagent.desktop
install -dm755 /usr/lib/systemd/user/graphical-session.target.wants
ln -sfn ../spice-vdagent.service /usr/lib/systemd/user/graphical-session.target.wants/spice-vdagent.service
