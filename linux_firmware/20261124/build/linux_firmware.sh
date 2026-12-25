# linux-firmware - binary blobs for GPUs (amdgpu, i915/xe DMC+GuC,
# nouveau GSP), Wi-Fi/Bluetooth (Intel, Atheros, MediaTek, Realtek,
# Broadcom), NICs and laptop audio (SOF, Cirrus/TI amps) on real hardware.
#
# Installed zstd-compressed (the kernel has FW_LOADER_COMPRESS_ZSTD) into
# /usr/lib/firmware (= /lib/firmware: /lib is a symlink to usr/lib).
# copy-firmware.sh runs serially without GNU parallel - fine, it is only
# zstd. No `make dedup` (needs rdfind): duplicates stay as copies.
#
# Into an empty directory first: copy-firmware.sh makes its links with a plain
# `ln -s`, which stops at the ones of an older version and puts a broken link
# inside a directory that is already linked.
rm -rf dest
make DESTDIR="$PWD/dest" FIRMWAREDIR=/firmware install-zst

# SplashOS is a desktop/laptop x86_64 distro: drop the blobs that can
# never load there - Qualcomm SoC firmware (phones/ARM laptops; the x86
# Qualcomm Wi-Fi/Bluetooth blobs live in ath10k/ath11k/ath12k/qca) and
# datacenter NICs / smart switches. Saves ~850 MB.
for d in qcom netronome mellanox mrvl/prestera qed dpaa2 liquidio cxgb4 bnx2x; do
    rm -rf "dest/firmware/$d" "/usr/lib/firmware/$d"
done

# Over what is there; sof_firmware and wireless_regdb have files there too. cp
# does not replace a directory by a link or a link by a directory.
fw=/usr/lib/firmware
install -d "$fw"
(cd dest/firmware && find . -type l) | while read -r f; do
    if [ -d "$fw/$f" ] && [ ! -L "$fw/$f" ]; then rm -rfv "${fw:?}/$f"; fi
done
(cd dest/firmware && find . -mindepth 1 -type d) | while read -r f; do
    if [ -L "$fw/$f" ]; then rm -v "$fw/$f"; fi
done
cp -a --remove-destination dest/firmware/. "$fw/"
rm -rf dest

# Links of an older version whose file is gone
find "$fw" -xtype l -print -delete
