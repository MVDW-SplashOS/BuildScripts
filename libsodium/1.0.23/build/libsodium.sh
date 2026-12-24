# libsodium - crypto library; bcachefs-tools uses it for encrypted file
# systems (ChaCha20/Poly1305, scrypt key derivation).
./configure --prefix=/usr --disable-static

make
make install
