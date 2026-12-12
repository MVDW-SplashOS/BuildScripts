# SBC - the mandatory Bluetooth audio codec; PipeWire's BlueZ plugin
# (Bluetooth headphones and headsets) needs it.
./configure --prefix=/usr \
    --disable-static \
    --disable-tester

make
make install
