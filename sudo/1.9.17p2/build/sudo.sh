# sudo - run a command as administrator. Members of wheel may, with their own
# password: the same group polkit asks for run0 and pkexec.
#
# No OpenSSL: only the log server and client use it (sending logs to another
# computer), and that code does not compile with OpenSSL 4.
./configure \
    --prefix=/usr \
    --libexecdir=/usr/lib \
    --sysconfdir=/etc \
    --with-rundir=/run/sudo \
    --with-vardir=/var/lib/sudo \
    --enable-tmpfiles.d=/usr/lib/tmpfiles.d \
    --docdir=/usr/share/doc/sudo-1.9.17p2 \
    --with-pam \
    --disable-openssl \
    --disable-log-server \
    --disable-log-client \
    --with-env-editor \
    --with-secure-path="/usr/sbin:/usr/bin" \
    --with-passprompt="[sudo] password for %p: "
make
make install

install -v -d -m750 /etc/sudoers.d
cat > /etc/sudoers.d/10-wheel << "EOF"
%wheel ALL=(ALL:ALL) ALL
EOF
chmod -v 440 /etc/sudoers.d/10-wheel
visudo -c

# Not system-session: pam_loginuid and pam_systemd in there are for logins,
# and sudo runs inside the session of the user.
install -v -d -m755 /etc/pam.d
cat > /etc/pam.d/sudo << "EOF"
auth      include     system-auth
account   include     system-account
session   required    pam_limits.so
session   required    pam_unix.so
EOF
chmod -v 644 /etc/pam.d/sudo
