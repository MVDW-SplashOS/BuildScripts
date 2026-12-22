# CEF - the Chromium Embedded Framework, SplashBrowser's engine: a minimal
# build of CEF 158.0.7 (Chromium 158.0.8127.108) like Spotify's official one,
# but with proprietary codecs (H.264, AAC) for protected video and patches
# that make its pages tabs to extensions, built for
# SplashBrowser and published on its releases (cef-158.0.7.2: CEF 158.0.7
# with our patches, the fourth number counting their changes; build
# arguments in the release notes). Widevine is not in it: Chromium downloads it per
# user. Nothing is compiled here: it goes to /usr/lib/cef in the
# layout the cef-dll-sys crate builds against (CEF_PATH) - Release and
# Resources merged at the top, then the headers, the C++ wrapper sources and
# archive.json - and splash_browser links its runtime files from there.
# Its libcef.so needs nss and nspr (and the GTK/X11/ALSA/CUPS stack).
# CEF's version (158.0.7, in the archive's name) must match the cef crate in
# SplashBrowser's Cargo.toml.
name="cef_binary_158.0.7+g8900448+chromium-158.0.8127.108_linux64_minimal.tar.bz2"
sha1="1dd95b999516149be4020d42b6c6603f749bdf40"
dest=/usr/lib/cef

rm -rf "$dest"
install -v -d "$dest"
cp -a Release/. "$dest/"
cp -a Resources/. "$dest/"
cp -a CMakeLists.txt cmake include libcef_dll CREDITS.html "$dest/"
# splash_browser compiles CEF's C++ wrapper with these CMake settings, which
# add -Werror: a newer GCC than CEF was tested with (GCC 16 here) warns
# where it did not, and the browser would fail to build. Warnings stay on.
sed -i '/^[[:space:]]*-Werror[[:space:]]/d' "$dest/cmake/cef_variables.cmake"
! grep -q -- '-Werror ' "$dest/cmake/cef_variables.cmake"
printf '{\n  "type": "minimal",\n  "name": "%s",\n  "sha1": "%s"\n}' "$name" "$sha1" > "$dest/archive.json"

# Chromium's sandbox helper, not setuid: it is only for kernels without user
# namespaces, and SplashOS has them (Flatpak needs them too)
chown root:root "$dest/chrome-sandbox"
chmod 755 "$dest/chrome-sandbox"

install -v -D -m644 CREDITS.html /usr/share/licenses/cef/CREDITS.html
test -f "$dest/libcef.so" && test -f "$dest/icudtl.dat" && test -d "$dest/locales"
