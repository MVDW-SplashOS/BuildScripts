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

# A plugin (also for the copy per user, which looks in site-packages too)
# keeps what QuickJS made of YouTube's player, so that a video is found in 2.5
# seconds and not in 9. Streams are then found before YouTube gives them: a
# program that plays them has to look at yt-dlp's available_at.
plugins="$(python3 -c 'import sysconfig; print(sysconfig.get_path("purelib"))')/yt_dlp_plugins/extractor"
install -v -d -m755 "$plugins"
cat > "$plugins/splash_player_cache.py" << "PLUGIN"
"""SplashOS: YouTube videos start seconds sooner.

For every video yt-dlp has QuickJS read YouTube's whole player (3 MB of
JavaScript, 5 to 7 seconds) to find the two functions it needs. yt-dlp can
keep the result, but has that switched off, because nothing cleans up the
files (4 MB each). This keeps the newest few, in yt-dlp's own cache. YouTube
has a new player every few days: only the first video after that takes long.

When anything goes wrong here, yt-dlp goes on with its own QuickJS provider.
"""

import contextlib
import pathlib

try:
    from yt_dlp.extractor.youtube.jsc._builtin.ejs import EJSBaseJCP
    from yt_dlp.extractor.youtube.jsc._builtin.quickjs import QuickJSJCP
    from yt_dlp.extractor.youtube.jsc.provider import (
        JsChallengeProviderRejectedRequest,
        register_preference,
        register_provider,
    )
    # what this builds on; another yt-dlp may not have it
    _FITS = (EJSBaseJCP._ENABLE_PREPROCESSED_PLAYER_CACHE is False
             and isinstance(EJSBaseJCP._CACHE_SECTION, str)
             and callable(EJSBaseJCP._real_bulk_solve))
except (ImportError, AttributeError):
    _FITS = False

KEEP = 4

if _FITS:
    @register_provider
    class SplashQuickJSJCP(QuickJSJCP):
        PROVIDER_NAME = 'quickjs-cached'
        _ENABLE_PREPROCESSED_PLAYER_CACHE = True

        def __init__(self, *args, **kwargs):
            super().__init__(*args, **kwargs)
            # another version of the scripts may prepare it in another way
            self._CACHE_SECTION = f'splash-player-{self._SCRIPT_VERSION}'

        def is_available(self):
            return self.ie.cache.enabled and super().is_available()

        def _players(self):
            """The kept players of all versions, the newest first."""
            root = pathlib.Path(self.ie.cache._get_root_dir())
            found = []
            for file in root.glob('splash-player-*/player*.json'):
                with contextlib.suppress(OSError):
                    found.append((file.stat().st_mtime, file))
            return [file for _, file in sorted(found, reverse=True)]

        def _forget(self, files):
            for file in files:
                with contextlib.suppress(OSError):
                    file.unlink()

        def _real_bulk_solve(self, requests):
            try:
                responses = list(super()._real_bulk_solve(requests))
                failed = next((r.error for r in responses if r.error), None)
            except Exception as e:
                failed = e
            if failed:
                # a kept player may be the reason
                self._forget(self._players())
                raise JsChallengeProviderRejectedRequest(f'the kept player did not work: {failed}')
            self._forget(self._players()[KEEP:])
            yield from responses

    @register_preference(SplashQuickJSJCP)
    def _preference(provider, requests):
        # just before yt-dlp's own QuickJS (850); deno, node and bun are faster
        return 851
PLUGIN
chmod 644 "$plugins/splash_player_cache.py"
python3 -I -m compileall -q "$plugins"

cat > /etc/yt-dlp.conf << "CONF"
# SplashOS: YouTube's JavaScript challenges run in QuickJS (qjs)
--js-runtimes quickjs
CONF

yt-dlp --version
