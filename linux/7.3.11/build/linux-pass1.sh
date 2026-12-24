make mrproper

make defconfig

# ---------------------------------------------------------------------------
# SplashOS kernel deltas on top of x86_64 defconfig.
#
# Kept as a fragment here (SourceStream ships only manifest.yml/build/patch
# with the tarball). merge_config -m only merges the fragment, olddefconfig
# then resolves the remaining symbols — the deltas that are valid stay =y,
# anything unsatisfiable shows up in the merge log instead of silently
# vanishing.
#
# - FRAMEBUFFER_CONSOLE: fixes the boot hang at the virtio-gpu/DRM console
#   handoff (previously worked around with nomodeset on the GRUB cmdline).
#   Needs FB=y (defconfig leaves it unset) and DRM_FBDEV_EMULATION=y, the
#   fbdev layer the console runs on with DRM drivers.
# - KEXEC / KEXEC_FILE: the bootloader edition (LinuxBoot-style) kexecs
#   into target kernels
# - EFI_STUB: the firmware boots the kernel image directly on UEFI
#   (the custom boot manager replaces GRUB)
# - EFIVAR_FS: efibootmgr needs it for --bootnext entries
# - OVERLAY_FS: the immutable desktop boots with systemd.volatile=overlay
#   (read-only image root + tmpfs upper layer)
# - USER_NS: Flatpak sandboxes apps through bubblewrap in an unprivileged
#   user namespace
# - FUSE_FS: AppImages mount their payload via FUSE; Flatpak's document
#   portal (xdg-desktop-portal) and ostree's rofiles-fuse use it too
# - SQUASHFS (+XZ/ZSTD): AppImage payloads are SquashFS images
# - FRAMEBUFFER_CONSOLE_DEFERRED_TAKEOVER + SPLASHOS_BOOTLOGO
#   (patch/splashos_bootlogo.patch): with "splashos.bootlogo" on the
#   cmdline the DRM fbdev emulation paints the boot logo before its first
#   modeset and fbcon waits for real console output, so the kexec handoff
#   from the Splash Boot Manager does not go black. Without the parameter
#   (the boot manager's own kernel) fbcon takes over immediately as before.
#
# Real hardware (x86_64 defconfig only covers VMs and old PCs):
# - built in (=y), because the boot manager boots WITHOUT an initramfs and
#   must reach its root and show its UI by itself: NVMe (+ Intel VMD/RST),
#   UAS USB disks, SD/eMMC, simpledrm on the firmware (GOP) framebuffer
#   (the display on AMD/NVIDIA until their driver loads), laptop input
#   (I2C-HID touchpads behind DesignWare/LPSS + pinctrl, multitouch,
#   Logitech receivers, Apple keyboards)
# - modules (=m), loaded by the desktop once its root (with linux-firmware)
#   is mounted: amdgpu/radeon/nouveau/xe, Wi-Fi (Intel, Atheros,
#   MediaTek, Realtek), Bluetooth, Intel SOF audio, USB4/Type-C,
#   laptop hotkeys
# - FW_LOADER_COMPRESS_*: linux-firmware is installed zstd-compressed
#
# Laptops of roughly the last 10 years (Intel Skylake .. Lunar/Panther Lake,
# AMD Ryzen 2000 .. current, NVIDIA hybrids, MacBooks 2015-2017):
# - i915 is a MODULE, never built in: Alder Lake and newer need GuC
#   firmware, which a built-in driver cannot load (no root filesystem yet)
#   -> the GPU fails after it took the screen from simpledrm -> black.
#   Loaded from the root, it gets linux-firmware. (Same for r8169's NIC
#   firmware.) The boot manager runs on simpledrm on every GPU.
# - Wi-Fi back to Intel 7260/iwldvm, Broadcom (brcmfmac: MacBooks, Dell),
#   older Realtek (rtlwifi), common USB Wi-Fi/Ethernet dongles
# - UVC webcams, Realtek card readers, sensor hubs (Intel ISH, AMD SFH:
#   accelerometer/light sensor), Elan/Synaptics touchpads, Apple SPI
#   keyboards + bcm5974 trackpads, vendor hotkey/battery drivers (Lenovo,
#   ASUS, Dell, HP, Acer, MSI, Toshiba, Samsung, Sony, Fujitsu, Huawei, LG,
#   Apple gmux), Intel/AMD power management (PMC, PMF, RAPL, thermal)
# - audio: the usual HDA codecs one by one (7.x split them), Intel SOF
#   Skylake .. Panther Lake incl. SoundWire and DMIC machine drivers, AMD
#   ACP (Renoir, Rembrandt, Phoenix) + SOF
# - the HDA controller (SND_HDA_INTEL, =y in defconfig) is a MODULE like its
#   codecs: built in, it probes before there is a root filesystem to load a
#   codec module from, says "Cannot probe codecs, giving up" and never tries
#   again -> no sound card at all, PipeWire only has its "Dummy Output"
#
# File systems of an installed SplashOS (the installer offers both):
# - BTRFS_FS built in: the SplashOS root can be btrfs without an initramfs
#   module, and the boot manager (same kernel, no initramfs) can read it
# - bcachefs is out of tree since Linux 6.18: bcachefs_tools builds it as
#   a module against the build tree installed below. A module cannot
#   select kernel libraries, so what its Kconfig selects is switched on
#   here through visible options: BLK_DEV_INTEGRITY (CRC64), CRYPTO_LZ4/
#   LZ4HC (LZ4 compressors), CRYPTO_CHACHA20/CHACHA20POLY1305 (ChaCha20,
#   Poly1305 for encryption), KEYS, SYMBOLIC_ERRNAME; btrfs brings the
#   rest (RAID6_PQ, XOR_BLOCKS, XXHASH, ZSTD, ZLIB, SHA256, POSIX ACLs)
# ---------------------------------------------------------------------------
cat > splashos.fragment << "EOF"
CONFIG_FB=y
CONFIG_DRM_FBDEV_EMULATION=y
CONFIG_FRAMEBUFFER_CONSOLE=y
CONFIG_KEXEC=y
CONFIG_KEXEC_FILE=y
CONFIG_EFI_STUB=y
CONFIG_EFIVAR_FS=y
CONFIG_OVERLAY_FS=y
CONFIG_USER_NS=y
CONFIG_FUSE_FS=y
CONFIG_SQUASHFS=y
CONFIG_SQUASHFS_XZ=y
CONFIG_SQUASHFS_ZSTD=y
CONFIG_FRAMEBUFFER_CONSOLE_DEFERRED_TAKEOVER=y
CONFIG_SPLASHOS_BOOTLOGO=y
CONFIG_PINCTRL=y
CONFIG_COMMON_CLK=y
CONFIG_I2C_DESIGNWARE_CORE=y
CONFIG_LEDS_CLASS_MULTICOLOR=y
CONFIG_SND_SOC_SOF_HDA_LINK=y
CONFIG_BLK_DEV_NVME=y
CONFIG_VMD=y
CONFIG_USB_UAS=y
CONFIG_MMC=y
CONFIG_MMC_BLOCK=y
CONFIG_MMC_SDHCI=y
CONFIG_MMC_SDHCI_PCI=y
CONFIG_MMC_SDHCI_ACPI=y
CONFIG_SYSFB_SIMPLEFB=y
CONFIG_DRM_SIMPLEDRM=y
CONFIG_DRM_AMDGPU=m
CONFIG_DRM_AMD_DC=y
CONFIG_DRM_RADEON=m
CONFIG_DRM_NOUVEAU=m
CONFIG_DRM_XE=m
CONFIG_FW_LOADER_COMPRESS=y
CONFIG_FW_LOADER_COMPRESS_XZ=y
CONFIG_FW_LOADER_COMPRESS_ZSTD=y
CONFIG_HID_MULTITOUCH=y
CONFIG_I2C_HID_ACPI=y
CONFIG_I2C_DESIGNWARE_PLATFORM=y
CONFIG_I2C_DESIGNWARE_PCI=y
CONFIG_MFD_INTEL_LPSS_PCI=y
CONFIG_MFD_INTEL_LPSS_ACPI=y
CONFIG_PINCTRL_AMD=y
CONFIG_PINCTRL_SUNRISEPOINT=y
CONFIG_PINCTRL_CANNONLAKE=y
CONFIG_PINCTRL_ICELAKE=y
CONFIG_PINCTRL_TIGERLAKE=y
CONFIG_PINCTRL_JASPERLAKE=y
CONFIG_PINCTRL_ALDERLAKE=y
CONFIG_PINCTRL_METEORLAKE=y
CONFIG_PINCTRL_INTEL_PLATFORM=y
CONFIG_PINCTRL_BAYTRAIL=y
CONFIG_PINCTRL_CHERRYVIEW=y
CONFIG_PINCTRL_GEMINILAKE=y
CONFIG_PINCTRL_BROXTON=y
CONFIG_PINCTRL_ELKHARTLAKE=y
CONFIG_HID_LOGITECH=y
CONFIG_HID_LOGITECH_DJ=y
CONFIG_HID_LOGITECH_HIDPP=y
CONFIG_HID_APPLE=y
CONFIG_HID_MICROSOFT=y
CONFIG_USB_XHCI_PCI_RENESAS=m
CONFIG_TYPEC=m
CONFIG_TYPEC_UCSI=m
CONFIG_UCSI_ACPI=m
CONFIG_USB4=m
CONFIG_MAC80211=y
CONFIG_IWLWIFI=m
CONFIG_IWLMVM=m
CONFIG_IWLMLD=m
CONFIG_ATH9K=m
CONFIG_ATH10K=m
CONFIG_ATH10K_PCI=m
CONFIG_ATH11K=m
CONFIG_ATH11K_PCI=m
CONFIG_ATH12K=m
CONFIG_MT7921E=m
CONFIG_MT7925E=m
CONFIG_RTW88=m
CONFIG_RTW88_8822CE=m
CONFIG_RTW88_8821CE=m
CONFIG_RTW88_8822BE=m
CONFIG_RTW89=m
CONFIG_RTW89_8852AE=m
CONFIG_RTW89_8852BE=m
CONFIG_RTW89_8852CE=m
CONFIG_IGB=m
CONFIG_IGC=m
CONFIG_USB_USBNET=m
CONFIG_USB_RTL8152=m
CONFIG_USB_NET_CDCETHER=m
CONFIG_BT=m
CONFIG_BT_HCIBTUSB=m
CONFIG_SND_HDA_INTEL=m
CONFIG_SND_HDA_CODEC_REALTEK=m
CONFIG_SND_HDA_CODEC_HDMI=m
CONFIG_SND_HDA_GENERIC=m
CONFIG_SND_SOC=m
CONFIG_SND_SOC_SOF_TOPLEVEL=y
CONFIG_SND_SOC_SOF_PCI=m
CONFIG_SND_SOC_SOF_INTEL_TOPLEVEL=y
CONFIG_SND_SOC_SOF_TIGERLAKE=m
CONFIG_SND_SOC_SOF_ALDERLAKE=m
CONFIG_SND_SOC_SOF_METEORLAKE=m
CONFIG_SND_SOC_SOF_LUNARLAKE=m
CONFIG_SND_SOC_SOF_HDA_AUDIO_CODEC=y
CONFIG_DRM_I915=m
CONFIG_DRM_AMDGPU_SI=y
CONFIG_DRM_AMDGPU_CIK=y
CONFIG_R8169=m
CONFIG_IWLDVM=m
CONFIG_BRCMFMAC=m
CONFIG_BRCMFMAC_PCIE=y
CONFIG_BRCMFMAC_USB=y
CONFIG_RTL8723BE=m
CONFIG_RTL8188EE=m
CONFIG_RTL8192EE=m
CONFIG_RTL8821AE=m
CONFIG_RTW88_8723DE=m
CONFIG_RTW88_8821CU=m
CONFIG_RTW88_8822BU=m
CONFIG_RTL8XXXU=m
CONFIG_MT7601U=m
CONFIG_RT2800USB=m
CONFIG_MT76x2E=m
CONFIG_MT7921U=m
CONFIG_USB_NET_AX88179_178A=m
CONFIG_USB_NET_CDC_NCM=m
CONFIG_MEDIA_SUPPORT=m
CONFIG_MEDIA_USB_SUPPORT=y
CONFIG_MEDIA_CAMERA_SUPPORT=y
CONFIG_USB_VIDEO_CLASS=m
CONFIG_MISC_RTSX_PCI=m
CONFIG_MISC_RTSX_USB=m
CONFIG_MMC_REALTEK_PCI=m
CONFIG_MMC_REALTEK_USB=m
CONFIG_INTEL_ISH_HID=m
CONFIG_AMD_SFH_HID=m
CONFIG_IIO=m
CONFIG_HID_SENSOR_HUB=m
CONFIG_HID_SENSOR_ACCEL_3D=m
CONFIG_HID_SENSOR_ALS=m
CONFIG_HID_ASUS=m
CONFIG_HID_LENOVO=m
CONFIG_HID_RMI=m
CONFIG_RMI4_CORE=m
CONFIG_RMI4_SMB=m
CONFIG_MOUSE_ELAN_I2C=m
CONFIG_MOUSE_ELAN_I2C_SMBUS=y
CONFIG_MOUSE_SYNAPTICS_I2C=m
CONFIG_MOUSE_BCM5974=m
CONFIG_KEYBOARD_APPLESPI=m
CONFIG_INPUT_SOC_BUTTON_ARRAY=m
CONFIG_INTEL_INT0002_VGPIO=m
CONFIG_ACPI_WMI=m
CONFIG_IDEAPAD_LAPTOP=m
CONFIG_LENOVO_YMC=m
CONFIG_ASUS_WMI=m
CONFIG_ASUS_NB_WMI=m
CONFIG_DELL_LAPTOP=m
CONFIG_DELL_WMI=m
CONFIG_HP_WMI=m
CONFIG_ACER_WMI=m
CONFIG_MSI_WMI=m
CONFIG_ACPI_TOSHIBA=m
CONFIG_SAMSUNG_LAPTOP=m
CONFIG_SONY_LAPTOP=m
CONFIG_FUJITSU_LAPTOP=m
CONFIG_HUAWEI_WMI=m
CONFIG_LG_LAPTOP=m
CONFIG_APPLE_GMUX=m
CONFIG_AMD_PMC=m
CONFIG_AMD_PMF=m
CONFIG_INTEL_PMC_CORE=m
CONFIG_INT340X_THERMAL=m
CONFIG_INTEL_RAPL=m
CONFIG_SENSORS_CORETEMP=m
CONFIG_SENSORS_K10TEMP=m
CONFIG_X86_AMD_PSTATE=y
CONFIG_INTEL_MEI_ME=m
CONFIG_TYPEC_DP_ALTMODE=m
CONFIG_I2C_DESIGNWARE_AMDPSP=y
CONFIG_HIBERNATION=y
CONFIG_SND_USB_AUDIO=m
CONFIG_SND_HDA_CODEC_ALC269=m
CONFIG_SND_HDA_CODEC_ALC662=m
CONFIG_SND_HDA_CODEC_ALC268=m
CONFIG_SND_HDA_CODEC_ALC882=m
CONFIG_SND_HDA_CODEC_CONEXANT=m
CONFIG_SND_HDA_CODEC_CS8409=m
CONFIG_SND_HDA_CODEC_CS420X=m
CONFIG_SND_HDA_CODEC_SENARYTECH=m
CONFIG_SND_HDA_CODEC_SIGMATEL=m
CONFIG_SND_HDA_CODEC_ANALOG=m
CONFIG_SND_HDA_CODEC_CA0132=m
CONFIG_SND_HDA_CODEC_HDMI_INTEL=m
CONFIG_SND_HDA_CODEC_HDMI_ATI=m
CONFIG_SND_HDA_CODEC_HDMI_NVIDIA=m
CONFIG_SND_HDA_CODEC_HDMI_GENERIC=m
CONFIG_SND_SOC_SOF_SKYLAKE=m
CONFIG_SND_SOC_SOF_KABYLAKE=m
CONFIG_SND_SOC_SOF_APOLLOLAKE=m
CONFIG_SND_SOC_SOF_GEMINILAKE=m
CONFIG_SND_SOC_SOF_CANNONLAKE=m
CONFIG_SND_SOC_SOF_COFFEELAKE=m
CONFIG_SND_SOC_SOF_COMETLAKE=m
CONFIG_SND_SOC_SOF_ICELAKE=m
CONFIG_SND_SOC_SOF_JASPERLAKE=m
CONFIG_SND_SOC_SOF_ELKHARTLAKE=m
CONFIG_SND_SOC_SOF_PANTHERLAKE=m
CONFIG_SND_SOC_SOF_INTEL_SOUNDWIRE=m
CONFIG_SND_SOC_INTEL_MACH=y
CONFIG_SND_SOC_INTEL_SKL_HDA_DSP_GENERIC_MACH=m
CONFIG_SND_SOC_INTEL_SOUNDWIRE_SOF_MACH=m
CONFIG_SND_SOC_INTEL_SOF_SSP_AMP_MACH=m
CONFIG_SND_SOC_DMIC=m
CONFIG_SND_SOC_AMD_ACP=m
CONFIG_SND_SOC_AMD_RENOIR=m
CONFIG_SND_SOC_AMD_RENOIR_MACH=m
CONFIG_SND_SOC_AMD_ACP6x=m
CONFIG_SND_SOC_AMD_YC_MACH=m
CONFIG_SND_SOC_AMD_PS=m
CONFIG_SND_SOC_AMD_PS_MACH=m
CONFIG_SND_SOC_SOF_AMD_TOPLEVEL=m
CONFIG_SND_SOC_SOF_AMD_RENOIR=m
CONFIG_SND_SOC_SOF_AMD_REMBRANDT=m
CONFIG_RT2X00=m
CONFIG_SPI=y
CONFIG_SPI_PXA2XX=m
CONFIG_KEYBOARD_GPIO=m
CONFIG_X86_PLATFORM_DRIVERS_DELL=y
CONFIG_X86_PLATFORM_DRIVERS_HP=y
CONFIG_INTEL_VSEC=m
CONFIG_INTEL_PMT_TELEMETRY=m
CONFIG_POWERCAP=y
CONFIG_CRYPTO_DEV_CCP=y
CONFIG_CRYPTO_DEV_CCP_DD=y
CONFIG_CRYPTO_DEV_SP_PSP=y
CONFIG_SND_HDA_CODEC_CIRRUS=m
CONFIG_SOUNDWIRE=m
CONFIG_SOUNDWIRE_INTEL=m
CONFIG_SND_SOC_SOF_INTEL_SOUNDWIRE_LINK_BASELINE=m
CONFIG_SND_SOC_INTEL_USER_FRIENDLY_LONG_NAMES=y
CONFIG_TEE=m
CONFIG_AMDTEE=m
CONFIG_INTEL_HID_EVENT=m
CONFIG_INTEL_VBTN=m
CONFIG_THINKPAD_ACPI=m
CONFIG_BTRFS_FS=y
CONFIG_BTRFS_FS_POSIX_ACL=y
CONFIG_BLK_DEV_INTEGRITY=y
CONFIG_CRYPTO_LZ4=y
CONFIG_CRYPTO_LZ4HC=y
CONFIG_CRYPTO_CHACHA20=y
CONFIG_CRYPTO_CHACHA20POLY1305=y
CONFIG_KEYS=y
CONFIG_SYMBOLIC_ERRNAME=y
EOF

./scripts/kconfig/merge_config.sh -m .config splashos.fragment
make olddefconfig
rm splashos.fragment

# Fail the build if any delta did not survive kconfig resolution (a renamed
# or newly constrained symbol must be noticed here, not at boot time).
for sym in FRAMEBUFFER_CONSOLE KEXEC KEXEC_FILE EFI_STUB EFIVAR_FS \
           OVERLAY_FS USER_NS FUSE_FS SQUASHFS SQUASHFS_XZ SQUASHFS_ZSTD \
           FRAMEBUFFER_CONSOLE_DEFERRED_TAKEOVER SPLASHOS_BOOTLOGO; do
    grep -q "^CONFIG_${sym}=y$" .config || {
        echo "FATAL: CONFIG_${sym} missing from the kernel config" >&2
        exit 1
    }
done
# Real-hardware drivers the boot manager and the desktop cannot do without
# (=y: needed before any root filesystem exists; =m: loaded from the root).
for sym in BLK_DEV_NVME VMD USB_UAS MMC_BLOCK MMC_SDHCI_PCI SYSFB_SIMPLEFB \
           DRM_SIMPLEDRM HID_MULTITOUCH I2C_HID_ACPI I2C_DESIGNWARE_PLATFORM \
           PINCTRL_AMD PINCTRL_TIGERLAKE FW_LOADER_COMPRESS_ZSTD; do
    grep -q "^CONFIG_${sym}=y$" .config || {
        echo "FATAL: CONFIG_${sym} is not built in" >&2
        exit 1
    }
done
for sym in DRM_AMDGPU DRM_NOUVEAU DRM_XE DRM_I915 IWLWIFI IWLDVM MT7921E RTW89_8852BE \
           BRCMFMAC USB_VIDEO_CLASS SND_SOC_SOF_TIGERLAKE SND_HDA_CODEC_ALC269 \
           AMD_PMC INTEL_PMC_CORE MMC_REALTEK_PCI; do
    grep -q "^CONFIG_${sym}=[ym]$" .config || {
        echo "FATAL: CONFIG_${sym} missing from the kernel config" >&2
        exit 1
    }
done
# btrfs built in; what the out-of-tree bcachefs module needs from the kernel
for sym in BTRFS_FS; do
    grep -q "^CONFIG_${sym}=y$" .config || {
        echo "FATAL: CONFIG_${sym} is not built in" >&2
        exit 1
    }
done
for sym in CRC32 CRC64 FS_POSIX_ACL EXPORTFS LZ4_COMPRESS LZ4_DECOMPRESS LZ4HC_COMPRESS \
           ZLIB_DEFLATE ZLIB_INFLATE ZSTD_COMPRESS ZSTD_DECOMPRESS CRYPTO_LIB_SHA256 \
           CRYPTO_LIB_CHACHA CRYPTO_LIB_POLY1305 KEYS RAID6_PQ XOR_BLOCKS XXHASH SYMBOLIC_ERRNAME; do
    grep -q "^CONFIG_${sym}=[ym]$" .config || {
        echo "FATAL: CONFIG_${sym} (needed by the bcachefs module) is missing" >&2
        exit 1
    }
done
# i915/r8169 must NOT be built in (firmware is only on the root filesystem),
# nor the HDA controller (its codec modules are only there as well)
for sym in DRM_I915 R8169 SND_HDA_INTEL; do
    grep -q "^CONFIG_${sym}=m$" .config || {
        echo "FATAL: CONFIG_${sym} must be a module" >&2
        exit 1
    }
done

make
make modules_install

# ---------------------------------------------------------------------------
# Build tree for out-of-tree modules, like a distribution's linux-headers
# (bcachefs_tools builds bcachefs.ko against it): config, symbol table,
# generated headers, Kconfig files, scripts/ with its host tools, objtool.
# /lib/modules/<release>/build points here instead of at the deleted
# source directory.
# ---------------------------------------------------------------------------
KREL=$(make -s kernelrelease)
kbuild=/usr/src/linux-$KREL
rm -rf "$kbuild"
install -d "$kbuild/arch/x86/kernel" "$kbuild/kernel" "$kbuild/tools/objtool"
install -m644 -t "$kbuild" .config Makefile Module.symvers System.map
install -m644 -t "$kbuild/kernel" kernel/Makefile
install -m644 -t "$kbuild/arch/x86" arch/x86/Makefile
install -m644 -t "$kbuild/arch/x86/kernel" arch/x86/kernel/asm-offsets.s
install -m755 -t "$kbuild/tools/objtool" tools/objtool/objtool
cp -a scripts include "$kbuild/"
cp -a arch/x86/include "$kbuild/arch/x86/"
find . -name 'Kconfig*' -exec install -Dm644 {} "$kbuild/{}" \;
find "$kbuild/scripts" -name '*.o' -delete
ln -sfn "$kbuild" "/lib/modules/$KREL/build"
ln -sfn "$kbuild" "/lib/modules/$KREL/source"

cp -iv arch/x86/boot/bzImage /boot/vmlinuz-7.3.11-splashos-13.1-systemd
cp -iv System.map /boot/System.map-7.3.11
cp -iv .config /boot/config-7.3.11
cp -r Documentation -T /usr/share/doc/linux-7.3.11

install -v -m755 -d /etc/modprobe.d

cat > /etc/modprobe.d/usb.conf << "EOF"
# Begin /etc/modprobe.d/usb.conf

install ohci_hcd /sbin/modprobe ehci_hcd ; /sbin/modprobe -i ohci_hcd ; true
install uhci_hcd /sbin/modprobe ehci_hcd ; /sbin/modprobe -i uhci_hcd ; true

# End /etc/modprobe.d/usb.conf
EOF
