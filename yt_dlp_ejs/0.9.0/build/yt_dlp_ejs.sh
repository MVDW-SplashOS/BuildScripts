# yt-dlp-ejs - the scripts yt-dlp runs in QuickJS to solve YouTube's
# JavaScript challenges. The source needs npm packages and deno/node to
# bundle, so the source is upstream's wheel (pure Python plus the bundled
# JavaScript), installed into the system's site-packages. Pinned to the
# version yt_dlp's pyproject.toml asks for.
site="$(python3 -c 'import sysconfig; print(sysconfig.get_path("purelib"))')"
rm -rf "$site/yt_dlp_ejs" "$site"/yt_dlp_ejs-*.dist-info
cp -r yt_dlp_ejs yt_dlp_ejs-*.dist-info "$site/"
find "$site/yt_dlp_ejs" -type d -exec chmod 755 {} +
find "$site/yt_dlp_ejs" "$site"/yt_dlp_ejs-*.dist-info -type f -exec chmod 644 {} +
python3 -I -m compileall -q "$site/yt_dlp_ejs"

python3 -I -c 'import yt_dlp_ejs.yt.solver as s; print("yt_dlp_ejs: solver of", len(s.core()) + len(s.lib()), "bytes")'
