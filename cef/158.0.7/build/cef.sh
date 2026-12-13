# CEF - the Chromium Embedded Framework, SplashBrowser's engine: Spotify's
# official minimal build (cef-builds.spotifycdn.com) for Chromium
# 158.0.8127.108. Nothing is compiled here: it goes to /usr/lib/cef in the
# layout the cef-dll-sys crate builds against (CEF_PATH) - Release and
# Resources merged at the top, then the headers, the C++ wrapper sources and
# archive.json - and splash_browser links its runtime files from there.
# Its libcef.so needs nss and nspr (and the GTK/X11/ALSA/CUPS stack).
# The version must match the cef crate in SplashBrowser's Cargo.toml.
name="cef_binary_158.0.7+g8900448+chromium-158.0.8127.108_linux64_minimal.tar.bz2"
sha1="8254a68ce46a6eff19c76ad964dcab5f5d50b02d"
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

# Chromium's setuid sandbox helper (used where user namespaces are not)
chown root:root "$dest/chrome-sandbox"
chmod 4755 "$dest/chrome-sandbox"

install -v -D -m644 CREDITS.html /usr/share/licenses/cef/CREDITS.html
test -f "$dest/libcef.so" && test -f "$dest/icudtl.dat" && test -d "$dest/locales"
