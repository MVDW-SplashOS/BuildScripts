# PDFio - reads and writes PDF files, in plain C. libcupsfilters uses it since
# 2.2, in place of qpdf.
./configure --prefix=/usr \
    --enable-shared \
    --disable-static

make
make install
