# swtpm - the TPM of one virtual machine as a process, with its state in a
# folder. Its other programs (swtpm_setup and so on) make certificates for a
# chip; Virtuals does not use them.
./autogen.sh --prefix=/usr --sysconfdir=/etc --localstatedir=/var --with-openssl --without-cuse --without-selinux --disable-static --disable-tests
make
make install

# its own tests
rm -rf /usr/libexec/installed-tests/swtpm
rmdir --ignore-fail-on-non-empty /usr/libexec/installed-tests
