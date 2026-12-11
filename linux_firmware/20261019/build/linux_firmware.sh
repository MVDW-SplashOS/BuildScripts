# linux-firmware - binary blobs for GPUs (amdgpu, i915/xe DMC+GuC,
# nouveau GSP), Wi-Fi/Bluetooth (Intel, Atheros, MediaTek, Realtek,
# Broadcom), NICs and laptop audio (SOF, Cirrus/TI amps) on real hardware.
#
# Installed zstd-compressed (the kernel has FW_LOADER_COMPRESS_ZSTD) into
# /usr/lib/firmware (= /lib/firmware: /lib is a symlink to usr/lib).
# copy-firmware.sh runs serially without GNU parallel - fine, it is only
# zstd. No `make dedup` (needs rdfind): duplicates stay as copies.
make FIRMWAREDIR=/usr/lib/firmware install-zst

# SplashOS is a desktop/laptop x86_64 distro: drop the blobs that can
# never load there - Qualcomm SoC firmware (phones/ARM laptops; the x86
# Qualcomm Wi-Fi/Bluetooth blobs live in ath10k/ath11k/ath12k/qca) and
# datacenter NICs / smart switches. Saves ~850 MB.
for d in qcom netronome mellanox mrvl/prestera qed dpaa2 liquidio cxgb4 bnx2x; do
    rm -rf "/usr/lib/firmware/$d"
done
