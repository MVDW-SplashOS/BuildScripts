# 7-Zip - Igor Pavlov's 7zz: 7z, ZIP, RAR (RAR5 too, and encrypted), tar and
# more. SplashOS Downloads unpacks Usenet downloads with it. Built without
# assembler (no UASM/asmc in the distro): plain gcc, a little slower.
# The RAR decoder is under the unRAR license restriction (DOC/License.txt).
cd CPP/7zip/Bundles/Alone2
# 7-Zip builds with -Werror (CFLAGS_WARN_WALL); GCC 16 warns where older
# compilers did not (a false -Warray-bounds in HandlerCont.cpp). Keep the
# warnings, without failing on them.
make -j"$(nproc)" -f ../../cmpl_gcc.mak CFLAGS_WARN_WALL="-Wall -Wextra"
install -v -D -m755 b/g/7zz /usr/bin/7zz
cd ../../../..
install -v -D -m644 DOC/License.txt /usr/share/licenses/sevenzip/License.txt

# it runs (no pipe into head: 7zz would die of SIGPIPE, and the build with it)
7zz i > /dev/null && echo "7zz works"
