# Event notification library (BLFS); tor needs it.
# event_rpcgen.py asks for "python", which SplashOS doesn't have (python3).
sed -i 's/python/&3/' event_rpcgen.py

./configure --prefix=/usr --disable-static

make
make install
