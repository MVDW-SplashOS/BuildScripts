# QuickJS - a small JavaScript engine (qjs). yt-dlp runs YouTube's player
# JavaScript in it (with yt_dlp_ejs) to unlock every format; without one
# YouTube has fewer formats and yt-dlp warns. Bellard's QuickJS, plain make.
make -j"$(nproc)"
make install PREFIX=/usr

qjs -e 'console.log("qjs " + (6 * 7))'
