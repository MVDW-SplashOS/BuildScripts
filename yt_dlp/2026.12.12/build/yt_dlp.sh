# yt-dlp - downloads video and audio from YouTube and ~1800 other sites;
# SplashOS Downloads (splash_downloads) runs it, with ffmpeg to join the
# streams. Installed as upstream ships it: a zipapp run by python3, built
# here from the source tree with Python's own zipapp module (no pip, no
# build backend). Downloads also keeps a copy per user that "Update Video
# Support" updates, because sites change faster than the image.
#
# YouTube needs a JavaScript runtime for all its formats: QuickJS (quickjs)
# with the solver scripts (yt_dlp_ejs). yt-dlp only enables deno by itself,
# so the system configuration turns QuickJS on.
rm -rf zipapp
mkdir zipapp
cp -r yt_dlp zipapp/
cp yt_dlp/__main__.py zipapp/__main__.py
find zipapp -name __pycache__ -prune -exec rm -rf {} +
python3 -m zipapp zipapp --compress --python "/usr/bin/python3" --output yt-dlp.zipapp
rm -rf zipapp

install -v -D -m755 yt-dlp.zipapp /usr/bin/yt-dlp
install -v -D -m644 yt-dlp.1 /usr/share/man/man1/yt-dlp.1
install -v -D -m644 completions/bash/yt-dlp /usr/share/bash-completion/completions/yt-dlp 2>/dev/null || true

cat > /etc/yt-dlp.conf << "CONF"
# SplashOS: YouTube's JavaScript challenges run in QuickJS (qjs)
--js-runtimes quickjs
CONF

yt-dlp --version
