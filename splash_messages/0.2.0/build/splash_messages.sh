# splash-messages - SplashOS Messages: chats of several services in one
# window. Needs gtk4, splash_adwaita, go, cmake, protobuf (protoc, for Signal's
# formats) and the cef package, as surf_browser does: it uses Surf's engine.
# Crates are vendored in the release tarball: offline build.
export CARGO_HOME="$PWD/.cargo-home"
export CEF_PATH=/usr/lib/cef
cargo build --release --offline
# the program that connects to WhatsApp, Telegram and the others: Go, with
# its modules in the tarball too (goolm: no libolm is needed)
export GOCACHE="$PWD/.go-cache" GOPATH="$PWD/.go" GOFLAGS=-mod=vendor GOTOOLCHAIN=local
(cd bridge && go build -tags goolm -trimpath -buildvcs=false -ldflags "-s -w" -o ../splash-messages-bridge .)

# The binary, with links to CEF's runtime files next to it: Chromium looks
# for them in the binary's folder, and the binary finds libcef.so there.
lib=/usr/lib/splash-messages
rm -rf "$lib"
install -v -D -m755 target/release/splash-messages "$lib/splash-messages"
install -v -D -m755 splash-messages-bridge "$lib/splash-messages-bridge"
for f in /usr/lib/cef/*; do
    case "$(basename "$f")" in
        include|libcef_dll|cmake|CMakeLists.txt|archive.json|CREDITS.html) ;;
        *) ln -sv "$f" "$lib/" ;;
    esac
done
ln -sfv ../lib/splash-messages/splash-messages /usr/bin/splash-messages

app=com.splashos.Messages
install -v -D -m644 data/$app.desktop /usr/share/applications/$app.desktop
install -v -D -m644 data/$app.svg /usr/share/icons/hicolor/scalable/apps/$app.svg
install -v -D -m644 data/$app-symbolic.svg /usr/share/icons/hicolor/symbolic/apps/$app-symbolic.svg
gtk4-update-icon-cache -qtf /usr/share/icons/hicolor 2>/dev/null || true
# its settings in SplashOS Settings
install -v -D -m644 data/settings/$app.json /usr/share/splashos/settings/$app.json
update-desktop-database -q /usr/share/applications 2>/dev/null || true
