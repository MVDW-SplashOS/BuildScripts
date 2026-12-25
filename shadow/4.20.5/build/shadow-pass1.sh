sed -i 's/groups$(EXEEXT) //' src/Makefile.in
find man -name Makefile.in -exec sed -i 's/groups\.1 / /'   {} \;
find man -name Makefile.in -exec sed -i 's/getspnam\.3 / /' {} \;
find man -name Makefile.in -exec sed -i 's/passwd\.5 / /'   {} \;

# Use the more secure YESCRYPT password hashing method (LFS 8.30)
sed -e 's:#ENCRYPT_METHOD SHA512:ENCRYPT_METHOD YESCRYPT:' \
    -e 's:/var/spool/mail:/var/mail:'                   \
    -e '/PATH=/{s@/sbin:@@;s@/bin:@@}'                  \
    -i etc/login.defs

sed -i 's:DICTPATH.*:DICTPATH\t/lib/cracklib/pw_dict:' etc/login.defs

# Without PAM: Linux-PAM is built after shadow, so a fresh build never has it
# here. An update compiles in a root that does, and configure would turn it on
# by itself; chpasswd below then fails, as system-auth has no password part.
touch /usr/bin/passwd
./configure --sysconfdir=/etc   \
            --disable-static    \
            --with-{b,yes}crypt \
            --without-libbsd    \
            --disable-logind    \
            --without-libpam    \
            --with-group-name-max-length=32

make
make exec_prefix=/usr install
make -C man install-man

# What a build with PAM left behind
rm -fv /etc/pam.d/{chfn,chpasswd,chsh,login,newusers,passwd,su}

pwconv
grpconv

mkdir -p /etc/default
useradd -D --gid 999

sed -i '/MAIL/s/yes/no/' /etc/default/useradd


echo "root:splashos" | chpasswd;
