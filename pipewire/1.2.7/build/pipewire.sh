# PipeWire - audio/video server: sound (pipewire-pulse replaces the
# PulseAudio daemon), screencast/camera portals, GNOME Shell recording.
# The session manager (WirePlumber) is its own package.
#
# v4l2: webcams as PipeWire nodes (camera portal, Flatpak apps).
# bluez5: Bluetooth headphones and headsets; needs bluez and sbc before it.
# Only the mandatory SBC codec - AAC, aptX and LDAC need packages SplashOS
# does not have.
meson setup build \
    --prefix=/usr \
    --buildtype=release \
    -Dsession-managers=[] \
    -Dexamples=disabled \
    -Dtests=disabled \
    -Ddocs=disabled \
    -Dman=disabled \
    -Djack=disabled \
    -Dpipewire-jack=disabled \
    -Dpipewire-v4l2=disabled \
    -Dv4l2=enabled \
    -Dlibcamera=disabled \
    -Dbluez5=enabled \
    -Dbluez5-backend-native-mm=disabled \
    -Dbluez5-codec-aptx=disabled \
    -Dbluez5-codec-ldac=disabled \
    -Dbluez5-codec-aac=disabled \
    -Dbluez5-codec-lc3=disabled \
    -Dbluez5-codec-lc3plus=disabled \
    -Dopus=disabled \
    -Dgstreamer=disabled \
    -Droc=disabled \
    -Davahi=disabled \
    -Decho-cancel-webrtc=disabled \
    -Dlibmysofa=disabled \
    -Dlv2=disabled \
    -Draop=disabled \
    -Dsdl2=disabled \
    -Dlibcanberra=enabled \
    -Dlibpulse=enabled \
    -Dselinux=disabled \
    -Dsystemd-user-service=enabled \
    -Dflatpak=enabled \
    -Dx11=enabled

ninja -C build
ninja -C build install
