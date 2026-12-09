# valgrind - ONLY the client request headers (valgrind.h, memcheck.h):
# bcachefs-tools includes <valgrind/memcheck.h> to annotate memory for
# valgrind runs. The macros are no-ops outside valgrind; the tool itself
# is not needed in the image. configure generates include/valgrind.h.
./configure --prefix=/usr

install -v -d /usr/include/valgrind
install -v -m644 include/valgrind.h memcheck/memcheck.h /usr/include/valgrind/
