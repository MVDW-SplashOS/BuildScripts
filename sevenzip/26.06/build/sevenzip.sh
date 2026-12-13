# 7-Zip - Igor Pavlov's 7zz: 7z, ZIP, RAR (RAR5 too, and encrypted), tar and
# more. SplashOS Downloads unpacks Usenet downloads with it. Built without
# assembler (no UASM/asmc in the distro): plain gcc, a little slower.
# The RAR decoder is under the unRAR license restriction (DOC/License.txt).
cd CPP/7zip/Bundles/Alone2
make -j"$(nproc)" -f ../../cmpl_gcc.mak
install -v -D -m755 b/g/7zz /usr/bin/7zz
cd ../../../..
install -v -D -m644 DOC/License.txt /usr/share/licenses/sevenzip/License.txt

7zz i | head -3
