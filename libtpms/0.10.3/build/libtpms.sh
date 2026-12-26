# libtpms - a TPM 2.0 in software, the chip Windows 11 asks for. For swtpm.
./autogen.sh --prefix=/usr --with-openssl --with-tpm2 --disable-static
make
make install
