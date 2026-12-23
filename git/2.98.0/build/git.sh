# git - version control. HTTPS remotes go through libcurl (buildmode 2: system
# trust store and HTTP/2), so curl has to be built before this.
# No Tcl/Tk in SplashOS: gitk and git-gui are left out. The manual pages need
# asciidoc and are not built. No debug data (-g is git's default): it is most
# of the installed size.
CFLAGS="-O2" ./configure --prefix=/usr \
    --with-gitconfig=/etc/gitconfig \
    --with-python=python3 \
    --with-openssl \
    --with-curl \
    --with-expat \
    --with-libpcre2 \
    --without-tcltk

# built-ins as links: about 140 copies of the same program otherwise
make INSTALL_SYMLINKS=1
make INSTALL_SYMLINKS=1 perllibdir="$(perl -MConfig -e 'print $Config{sitelib}')" install

# https:// is a helper program of its own; it is missing without an error
# when libcurl was not found
[ -e /usr/libexec/git-core/git-remote-https ] || {
    echo "FATAL: git was built without HTTPS support" >&2
    exit 1
}
