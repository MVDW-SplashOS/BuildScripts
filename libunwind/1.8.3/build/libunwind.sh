# libunwind - stack unwinding; bcachefs-tools prints backtraces with it.
./configure --prefix=/usr       \
            --disable-static    \
            --disable-tests

make
make install
