# alsa-ucm-conf - sound profiles: which switches of a sound chip belong to
# the speakers, the headphones and the microphone. PipeWire reads them
# through alsa-lib; laptops with SOF firmware and many USB devices have no
# usable outputs without. Needs alsa-lib 1.2.14 or newer (Syntax 8).
install -v -d /usr/share/alsa
rm -rf /usr/share/alsa/ucm2
cp -r --no-preserve=ownership ucm2 /usr/share/alsa/
