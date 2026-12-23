# sof-bin - Sound Open Firmware: what the sound processor of Intel laptops
# since about 2019 runs, and the topologies (which speakers, microphones and
# HDMI outputs there are). linux-firmware does not have these, only AMD's.
# Without them such a laptop has no built-in microphone, and with SoundWire
# no sound at all. The profiles for them are in alsa_ucm_conf.
#
# Compressed as linux_firmware does it; the links point to the compressed
# files then. The .ldc files only translate debug logs.
dest=/usr/lib/firmware/intel
for d in sof sof-tplg sof-ipc4 sof-ipc4-lib sof-ipc4-tplg; do
    rm -rf "${dest:?}/$d"
    find "$d" -type d -exec install -d "$dest/{}" \;
    find "$d" -type f ! -name '*.ldc' -exec zstd -q -f {} -o "$dest/{}.zst" \;
    find "$d" -type l ! -name '*.ldc' | while read -r l; do
        to="$(readlink "$l")"
        if [ -d "$l" ]; then
            ln -sfn "$to" "$dest/$l"
        else
            ln -sf "$to.zst" "$dest/$l.zst"
        fi
    done
done
ln -sfn sof-ipc4-tplg "$dest/sof-ace-tplg"

# the licenses ask to come along
install -v -d /usr/share/licenses/sof_firmware
install -v -m644 LICENCE.Intel LICENCE.NXP Notice.NXP /usr/share/licenses/sof_firmware/
