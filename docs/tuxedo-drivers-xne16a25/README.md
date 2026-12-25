# XMG NEO A25 (XNE16A25) TDP fix for tuxedo-drivers 4.25.0

## Symptom
UCC TDP sliders write to EC registers (0x0783-0x0785) and read back,
but CPU package power ignores them (stuck at enthusiast 85W / 75.3W).
Profile button yellow (enthusiast), not green (custom).

## Root cause
Board X6FR5xxY is shared with TUXEDO Stellaris 16 Gen7 AMD
(STELLARIS16A07), but SKU XNE16A25 is missing in tuxedo-drivers:
- tuxedo_io.c: no TDP min/max table for XNE16A25
  -> fixed by patches/x6fr5xx-tdp.patch (match by board name)
- uniwill_keyboard.h: XNE16A25 not in uniwill_custom_profile_mode_needed
  -> EC custom profile bit (0x0727 bit6) never set, TDP regs not enforced
  -> fixed by patches/xne16a25-custom-profile.patch

## Install (DKMS patches)
    sudo mkdir -p /etc/dkms/tuxedo-drivers/patches
    sudo cp patches/*.patch /etc/dkms/tuxedo-drivers/patches/
    sudo cp tuxedo-drivers.conf /etc/dkms/tuxedo-drivers.conf
    sudo dkms build -m tuxedo-drivers -v v4.25.0 -k (uname -r) --force
    sudo dkms install -m tuxedo-drivers -v v4.25.0 -k (uname -r) --force

Note: dkms install alone does NOT rebuild. build --force first.

## Verify
- Profile button green, UCC shows Custom
- journalctl -u uccd -b | grep "Set ODM TDPs"
- Set TDP 31/32/40, load CPU, package power ~37W (RAPL energy_uj)

Verified 2026-12-25, kernels 7.4.0-1-cachyos-bore and 6.18.69-1-cachyos-lts.
